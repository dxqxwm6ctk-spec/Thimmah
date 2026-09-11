#!/usr/bin/env bash
# فحص تطابق بصمة توقيع أندرويد مع المسجّل بـgoogle-services.json.
#
# ليش موجود: تسجيل الدخول بجوجل على أندرويد بيتحقق من التطبيق ببصمة شهادة
# التوقيع. لو بصمة الجهاز اللي عم تبني عليه مش مسجّلة بمشروع Firebase،
# بيفشل الدخول بخطأ ApiException: 10 (DEVELOPER_ERROR) — وهو خطأ مضلّل
# تماماً، بيبان وكأن في غلط بالكود أو بالإعدادات وهو بس بصمة ناقصة.
# صار فعلاً بهذا المشروع: الـjson كان مسجّل فيه بصمة جهاز تاني بس.
#
# الملفات المرتبطة:
#   tools/ios-signing-secrets.sh  → نظيره لمسار iOS (iOS ما بيستعمل بصمات)
#
# التشغيل:
#   bash tools/check-android-fingerprint.sh

set -uo pipefail

GS_JSON="android/app/google-services.json"
KEYSTORE="${ANDROID_KEYSTORE:-$HOME/.android/debug.keystore}"
ALIAS="${ANDROID_KEY_ALIAS:-androiddebugkey}"
STOREPASS="${ANDROID_STORE_PASS:-android}"

RED=$'\033[31m'; GREEN=$'\033[32m'; YELLOW=$'\033[33m'; BOLD=$'\033[1m'; RESET=$'\033[0m'

fail() { echo "${RED}✗${RESET} $*" >&2; }
ok()   { echo "${GREEN}✓${RESET} $*"; }
warn() { echo "${YELLOW}!${RESET} $*"; }

# keytool نادراً بيكون على PATH على ويندوز. منلاقيه من JAVA_HOME أو من
# JDK اللي بيجي مع Android Studio بدل ما نفشل ونقول "مش مثبّت".
find_keytool() {
  if command -v keytool >/dev/null 2>&1; then command -v keytool; return; fi
  local candidates=(
    "${JAVA_HOME:-}/bin/keytool.exe"
    "${JAVA_HOME:-}/bin/keytool"
    "/c/Program Files/Android/openjdk"/*/bin/keytool.exe
    "/c/Program Files/Android/Android Studio/jbr/bin/keytool.exe"
    "$HOME/AppData/Local/Programs/Android Studio/jbr/bin/keytool.exe"
  )
  for c in "${candidates[@]}"; do
    [ -f "$c" ] && { echo "$c"; return; }
  done
}

KEYTOOL="$(find_keytool)"
if [ -z "$KEYTOOL" ]; then
  fail "ما لقينا keytool. ثبّت JDK أو حدد JAVA_HOME."
  exit 1
fi

# على ويندوز الأمر اسمه python مش python3 عادةً.
PYTHON_BIN="$(command -v python3 || command -v python)"
if [ -z "$PYTHON_BIN" ]; then
  fail "ما لقينا بايثون — مطلوب لقراءة google-services.json."
  exit 1
fi

if [ ! -f "$GS_JSON" ]; then
  fail "ما في $GS_JSON — نزّله من Firebase Console."
  exit 1
fi

if [ ! -f "$KEYSTORE" ]; then
  fail "ما في keystore بـ$KEYSTORE"
  echo "  لو بتستعمل keystore تاني، حدده: ANDROID_KEYSTORE=/path/to.jks bash $0"
  exit 1
fi

echo "${BOLD}الـkeystore:${RESET} $KEYSTORE  (alias: $ALIAS)"

# البصمة المحلية. بنشيل النقطتين ونخليها حروف صغيرة لأن google-services.json
# بيخزنها بهالشكل، بينما keytool بيطبعها AA:BB:CC.
LOCAL_RAW="$("$KEYTOOL" -list -v -alias "$ALIAS" -keystore "$KEYSTORE" \
  -storepass "$STOREPASS" -keypass "$STOREPASS" 2>/dev/null | grep -i 'SHA1:' | head -1)"

if [ -z "$LOCAL_RAW" ]; then
  fail "ما قدرنا نقرأ البصمة من الـkeystore — تأكد من الـalias وكلمة المرور."
  exit 1
fi

LOCAL_SHA1="$(printf '%s' "$LOCAL_RAW" | sed 's/.*SHA1: *//' | tr -d ' \r')"
LOCAL_NORM="$(printf '%s' "$LOCAL_SHA1" | tr -d ':' | tr 'A-Z' 'a-z')"

echo "${BOLD}بصمة هذا الجهاز:${RESET} $LOCAL_SHA1"
echo ""

# PYTHONIOENCODING إلزامية على ويندوز: بايثون بيستعمل ترميز الكونسول
# (cp1252) افتراضياً وبينهار بـUnicodeEncodeError على أول حرف عربي.
PYTHONIOENCODING=utf-8 "$PYTHON_BIN" - "$GS_JSON" "$LOCAL_NORM" <<'PY'
import json, sys
gs, local = sys.argv[1], sys.argv[2]
d = json.load(open(gs, encoding='utf-8'))
hashes = []
for c in d.get('client', []):
    for o in c.get('oauth_client', []):
        ai = o.get('android_info')
        if ai and ai.get('certificate_hash'):
            hashes.append(ai['certificate_hash'].lower())

print(f"المسجّل بـgoogle-services.json: {len(hashes)} بصمة")
for h in hashes:
    mark = "  <-- هذا الجهاز" if h == local else ""
    print(f"  {h}{mark}")
print()

if local in hashes:
    print("\033[32m✓\033[0m البصمة مسجّلة — تسجيل الدخول بجوجل رح يشتغل.")
    sys.exit(0)

print("\033[31m✗\033[0m بصمة هذا الجهاز مش مسجّلة.")
print()
print("النتيجة: تسجيل الدخول بجوجل رح يفشل بخطأ ApiException: 10")
print("(DEVELOPER_ERROR) — وهو خطأ مضلّل بيبان وكأنه مشكلة بالكود.")
print()
print("الحل:")
print("  ١. Firebase Console ← إعدادات المشروع ← تطبيقات Android")
print("  ٢. Add fingerprint ← الصق البصمة المطبوعة فوق")
print("  ٣. نزّل google-services.json المحدّث وبدّله بـandroid/app/")
sys.exit(1)
PY
STATUS=$?

# تنبيه إضافي: بصمة الـrelease غير بصمة الـdebug، ولازم تتسجل كمان.
if [ "$STATUS" -eq 0 ] && [ "$KEYSTORE" = "$HOME/.android/debug.keystore" ]; then
  echo ""
  warn "هاي بصمة الـdebug بس. لما تبني release بمفتاحك الخاص، بصمته مختلفة"
  warn "ولازم تضيفها كمان لنفس المكان، وإلا بيفشل الدخول بنسخة الإنتاج."
fi

exit $STATUS
