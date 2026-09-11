#!/usr/bin/env bash
# فحص ملفات التوقيع وتوليد أسرار GitHub Actions لتطبيق ذمّتي.
#
# الملفات المرتبطة بهذا السكربت (لو عدّلت واحد راجع الباقي):
#   ios_signing/README.md              → شرح كل ملف والخطوات عند آبل
#   .github/workflows/ios-release.yml  → المستهلك الفعلي لهالأسرار
#   .github/workflows/ios-build.yml    → المسار غير الموقّع (ما بدّو ولا سرّ)
#
# فلسفة هالسكربت: ما بيطبع ولا سرّ إلا إذا عدّت كل الفحوصات. السبب إنه
# سرّ مكسور بينكشف بعد عشر دقائق بناء على رانر macOS، بينما نفس العطل
# بينمسك هون بثانية — وبرسالة بتقلك شو تعمل بالضبط مش بس إنه في غلط.
#
# التشغيل (لازم macOS أو Linux فيه openssl؛ على ويندوز استعمل Git Bash):
#   bash tools/ios-signing-secrets.sh

set -uo pipefail

SIGNING_DIR="${SIGNING_DIR:-ios_signing}"
OUTPUT_DIR="$SIGNING_DIR/secrets_base64"
BUNDLE_ID="com.alhasan.thimmah"

RED=$'\033[31m'; GREEN=$'\033[32m'; YELLOW=$'\033[33m'; BOLD=$'\033[1m'; RESET=$'\033[0m'

FAILURES=0
TEAM_ID=""

# على ويندوز الأمر اسمه python غالباً مش python3، وعلى لينكس بالعكس.
# منحدده مرة وحدة هون بدل ما نفترض اسم ونفشل بصمت عند قراءة البروفايل.
PYTHON_BIN="$(command -v python3 || command -v python || true)"
P12_PASSWORD=""

fail()  { echo "${RED}✗${RESET} $*" >&2; FAILURES=$((FAILURES + 1)); }
ok()    { echo "${GREEN}✓${RESET} $*"; }
warn()  { echo "${YELLOW}!${RESET} $*"; }
title() { echo ""; echo "${BOLD}$*${RESET}"; }

# يقرأ p12 بالصيغة الحديثة، وبيرجع يجرّب -legacy لو فشلت.
# السبب: سلسلة مفاتيح macOS بتصدّر p12 مشفّر بـRC2-40، و OpenSSL 3 ما
# بيحمّل RC2 افتراضاً — فبيفشل على ملف سليم تماماً ويخلّيك تشك فيه بلا داعي.
read_p12() {
  local file="$1" password="$2"
  P12_PASS="$password" openssl pkcs12 -in "$file" -passin env:P12_PASS -nodes 2>/dev/null \
    || P12_PASS="$password" openssl pkcs12 -in "$file" -passin env:P12_PASS -nodes -legacy 2>/dev/null
}

find_one() {
  find "$SIGNING_DIR" -maxdepth 1 -type f -name "$1" 2>/dev/null | head -1
}

# ─────────────────────────────────────────────────────────────────────
title "المجلد والملفات"
# ─────────────────────────────────────────────────────────────────────

if [ ! -d "$SIGNING_DIR" ]; then
  fail "المجلد $SIGNING_DIR مش موجود. اقرأ $SIGNING_DIR/README.md لتعرف شو تحط فيه."
  exit 1
fi

# فحص إن المجلد مستثنى من Git فعلاً. لو انرفعت الشهادة والمفتاح الخاص
# على مستودع، أي حدا بيوصله بيقدر يوقّع تطبيقات باسمك — والحل الوحيد
# إلغاء الشهادة وإعادة إنشاء كل شي.
if [ -d .git ] && ! git check-ignore -q "$SIGNING_DIR/p12_password.txt" 2>/dev/null; then
  fail "$SIGNING_DIR مش مستثنى من Git. ضيف سطر '$SIGNING_DIR/' لـ.gitignore قبل أي إشي."
  fail "لو انرفع المفتاح الخاص لازم تلغي الشهادة من Apple Developer وتعيد إنشاءها."
fi

CERT_FILE="$(find_one '*.cer')"; [ -z "$CERT_FILE" ] && CERT_FILE="$(find_one '*.pem')"
P12_FILE="$(find_one '*.p12')"
PASSWORD_FILE="$SIGNING_DIR/p12_password.txt"
AUTHKEY_FILE="$(find_one 'AuthKey_*.p8')"
mapfile -t PROFILES < <(find "$SIGNING_DIR" -maxdepth 1 -type f -name '*.mobileprovision' 2>/dev/null)

[ -n "$CERT_FILE" ] && ok "الشهادة: $CERT_FILE" || fail "ما في ملف شهادة (.cer أو .pem) بـ$SIGNING_DIR"
[ -n "$P12_FILE" ]  && ok "الـp12: $P12_FILE"   || fail "ما في ملف .p12 بـ$SIGNING_DIR"
[ -f "$PASSWORD_FILE" ] && ok "كلمة المرور: $PASSWORD_FILE" || fail "ما في $PASSWORD_FILE"
[ ${#PROFILES[@]} -gt 0 ] && ok "بروفايلات: ${#PROFILES[@]}" || fail "ما في ملف .mobileprovision بـ$SIGNING_DIR"
[ -n "$AUTHKEY_FILE" ] && ok "مفتاح API: $AUTHKEY_FILE" || warn "ما في AuthKey_*.p8 — مطلوب للرفع على TestFlight بس"

[ -f "$PASSWORD_FILE" ] && P12_PASSWORD="$(tr -d '\r\n' < "$PASSWORD_FILE")"

# ─────────────────────────────────────────────────────────────────────
title "الشهادة والمفتاح الخاص"
# ─────────────────────────────────────────────────────────────────────

if [ -n "$P12_FILE" ] && [ -f "$PASSWORD_FILE" ]; then
  P12_CONTENT="$(read_p12 "$P12_FILE" "$P12_PASSWORD")"

  if [ -z "$P12_CONTENT" ]; then
    fail "ما قدرنا نفتح الـp12 — لا بالصيغة الحديثة ولا بـ-legacy."
    fail "يعني كلمة المرور بـ$PASSWORD_FILE غلط، أو الملف ناقص."
  else
    ok "الـp12 انفتح وكلمة المرور صحيحة"

    # تطابق الشهادة مع المفتاح: لو الاثنين مش زوج، codesign بيفشل على
    # الرانر برسالة مبهمة عن هوية مش موجودة. المقارنة بالـmodulus قطعية.
    CERT_MODULUS="$(printf '%s' "$P12_CONTENT" | openssl x509 -noout -modulus 2>/dev/null | openssl md5)"
    KEY_MODULUS="$(printf '%s' "$P12_CONTENT" | openssl rsa -noout -modulus 2>/dev/null | openssl md5)"
    if [ -n "$CERT_MODULUS" ] && [ "$CERT_MODULUS" = "$KEY_MODULUS" ]; then
      ok "الشهادة والمفتاح الخاص زوج مطابق"
    else
      fail "الشهادة ما بتطابق المفتاح الخاص جوا الـp12 — التوقيع رح يفشل."
      fail "أعد تصدير الـp12 من سلسلة المفاتيح، واختار الشهادة *والمفتاح* تحتها مع بعض."
    fi

    # تاريخ الانتهاء: شهادة منتهية بتفشّل البناء بلا رسالة واضحة.
    EXPIRY="$(printf '%s' "$P12_CONTENT" | openssl x509 -noout -enddate 2>/dev/null | cut -d= -f2)"
    if [ -n "$EXPIRY" ]; then
      if printf '%s' "$P12_CONTENT" | openssl x509 -noout -checkend 0 >/dev/null 2>&1; then
        if printf '%s' "$P12_CONTENT" | openssl x509 -noout -checkend 2592000 >/dev/null 2>&1; then
          ok "الشهادة صالحة حتى: $EXPIRY"
        else
          warn "الشهادة بتنتهي خلال أقل من ٣٠ يوم ($EXPIRY) — جدّدها قريباً."
        fi
      else
        fail "الشهادة منتهية ($EXPIRY). أنشئ وحدة جديدة من Apple Developer ← Certificates."
      fi
    fi

    SUBJECT="$(printf '%s' "$P12_CONTENT" | openssl x509 -noout -subject 2>/dev/null)"

    # نوع الشهادة: Apple Distribution هي المطلوبة للرفع. شهادة Development
    # بتوقّع بس بتنرفض عند App Store Connect — وهذا بينكشف متأخر كثير.
    case "$SUBJECT" in
      *"Apple Distribution"*|*"iPhone Distribution"*) ok "نوع الشهادة: توزيع (صالحة للرفع)" ;;
      *"Apple Development"*|*"iPhone Developer"*)
        fail "هاي شهادة تطوير مش توزيع. App Store Connect بيرفض الرفع فيها."
        fail "المطلوب: Apple Developer ← Certificates ← + ← Apple Distribution." ;;
      *) warn "ما قدرنا نحدد نوع الشهادة من: $SUBJECT" ;;
    esac

    # الـTeam ID موجود بحقل OU داخل اسم الشهادة — منستخرجه بدل ما
    # تكتبه باليد وتغلط بحرف.
    TEAM_ID="$(printf '%s' "$SUBJECT" | sed -n 's/.*OU *= *\([A-Z0-9]\{10\}\).*/\1/p')"
    [ -n "$TEAM_ID" ] && ok "IOS_TEAM_ID المستخرج: $TEAM_ID" || warn "ما قدرنا نستخرج Team ID من الشهادة — خذه من Apple Developer ← Membership."
  fi

  # صيغة الـp12: أداة security على macOS بتطلب MAC بخوارزمية sha1.
  # ملف مصدَّر بإعدادات OpenSSL 3 الافتراضية بيستعمل sha256، و security
  # بيرفضه برسالة غامضة بالنص البناء.
  MAC_LINE="$(openssl pkcs12 -in "$P12_FILE" -info -noout -passin pass:"$P12_PASSWORD" 2>&1 | grep -i 'MAC:' || true)"
  if [ -z "$MAC_LINE" ]; then
    MAC_LINE="$(openssl pkcs12 -in "$P12_FILE" -info -noout -legacy -passin pass:"$P12_PASSWORD" 2>&1 | grep -i 'MAC:' || true)"
  fi
  case "$MAC_LINE" in
    *sha1*) ok "صيغة الـp12 مقبولة من security على macOS (MAC: sha1)" ;;
    "")     warn "ما قدرنا نقرأ صيغة الـMAC — تابع وراقب خطوة الاستيراد بالوركفلو." ;;
    *)
      fail "الـp12 بصيغة MAC غير sha1 ($MAC_LINE) — أداة security على macOS بترفضها."
      fail "أعد التصدير بهالأمر:"
      fail "  openssl pkcs12 -export -macalg sha1 -certpbe PBE-SHA1-3DES -keypbe PBE-SHA1-3DES \\"
      fail "    -inkey <المفتاح>.key -in <الشهادة>.pem -out ios_signing/certificate.p12"
      ;;
  esac
fi

# ─────────────────────────────────────────────────────────────────────
title "بروفايلات التوفير"
# ─────────────────────────────────────────────────────────────────────

for PROFILE in "${PROFILES[@]}"; do
  echo ""
  echo "  ${BOLD}$(basename "$PROFILE")${RESET}"

  # security cms موجودة على macOS بس؛ على Linux/Git Bash منستعمل openssl.
  PLIST_TMP="$(mktemp)"
  if command -v security >/dev/null 2>&1; then
    security cms -D -i "$PROFILE" > "$PLIST_TMP" 2>/dev/null
  else
    openssl smime -inform der -verify -noverify -in "$PROFILE" > "$PLIST_TMP" 2>/dev/null
  fi

  if [ ! -s "$PLIST_TMP" ]; then
    fail "  ما قدرنا نقرأ البروفايل — يمكن الملف تالف."
    rm -f "$PLIST_TMP"
    continue
  fi

  # قراءة القيم: PlistBuddy على macOS، وإلا بايثون.
  #
  # ملاحظة مهمة للي بيعدّل هون: المسار والمفتاح لازم ينمرّروا كـargv
  # (sys.argv) لا ينحطّوا داخل نص كود بايثون بالتنصيص.
  # السبب إنه على Git Bash بويندوز، mktemp بيرجّع مسار MSYS شكله
  # /tmp/tmp.XXXX، وبايثون الأصلي لويندوز ما بيعرف هالشكل — بيدوّر عليه
  # تحت C:\tmp وما بيلاقيه. Git Bash بيترجم المسارات بالـargv بس،
  # مش جوا نص الكود. وهاد بالضبط اللي كان مكسور: plist_get كانت
  # بترجع فاضي دايماً، والـ2>/dev/null كانت بتبلع الخطأ، فكل القيم
  # بتطلع فاضية وبتنقرأ وكأن البروفايل ناقص — بينما هو سليم تماماً.
  plist_get() {
    if [ -x /usr/libexec/PlistBuddy ]; then
      /usr/libexec/PlistBuddy -c "Print $1" "$PLIST_TMP" 2>/dev/null
    else
      "$PYTHON_BIN" -c '
import plistlib, sys
path, key = sys.argv[1], sys.argv[2]
with open(path, "rb") as f:
    value = plistlib.load(f)
for part in key.strip(":").split(":"):
    if not isinstance(value, dict) or part not in value:
        sys.exit(1)
    value = value[part]
# التواريخ بترجع datetime، وباقي القيم منطبعها كما هي.
print(value.isoformat() if hasattr(value, "isoformat") else value)
' "$PLIST_TMP" "$1" 2>/dev/null
    fi
  }

  P_NAME="$(plist_get ':Name')"
  P_APPID="$(plist_get ':Entitlements:application-identifier')"
  P_EXPIRY="$(plist_get ':ExpirationDate')"
  P_APS="$(plist_get ':Entitlements:aps-environment')"
  P_BUNDLE="${P_APPID#*.}"

  # لو حتى الاسم وapplication-identifier ما انقرأوا، فالعطل بالقارئ نفسه
  # مش بالبروفايل. منقولها صريحة بدل ما نتهم بروفايل سليم بإنه ناقص —
  # هاد بالضبط اللي صار لما كان القارئ بيفشل بصمت على ويندوز.
  if [ -z "$P_NAME" ] && [ -z "$P_APPID" ]; then
    fail "  ما قدرنا نقرأ قيم البروفايل — العطل بأداة القراءة مش بالبروفايل."
    [ -z "$PYTHON_BIN" ] && fail "  السبب: ما في بايثون مثبّت (مطلوب خارج macOS)."
    rm -f "$PLIST_TMP"
    continue
  fi

  echo "    الاسم: ${P_NAME:-غير معروف}"

  # معرّف الحزمة: بروفايل لحزمة تانية بيفشل التصدير برسالة مبهمة.
  if [ "$P_BUNDLE" = "$BUNDLE_ID" ]; then
    ok "  معرّف الحزمة مطابق: $P_BUNDLE"
  else
    fail "  معرّف الحزمة $P_BUNDLE ما بيطابق التطبيق ($BUNDLE_ID)."
    fail "  أنشئ بروفايل على App ID المطابق لـ$BUNDLE_ID."
  fi

  # تاريخ الانتهاء: بروفايل منتهي بيفشل البناء.
  if [ -n "$P_EXPIRY" ]; then
    echo "    ينتهي: $P_EXPIRY"
  fi

  # aps-environment: بدونها التطبيق بينبني وبينرفع وما بتوصله إشعارات.
  # وهذا بيصير لما تنشئ البروفايل *قبل* ما تفعّل Push على الـApp ID.
  if [ -n "$P_APS" ]; then
    ok "  aps-environment: $P_APS"
  else
    fail "  ما فيه aps-environment — الإشعارات ما رح تشتغل."
    fail "  فعّل Push Notifications على الـApp ID، بعدين أنشئ بروفايل *جديد*"
    fail "  (البروفايل القديم ما بيتحدّث لحاله بعد تفعيل الخاصية)."
  fi

  rm -f "$PLIST_TMP"
done

# ─────────────────────────────────────────────────────────────────────
title "مفتاح App Store Connect"
# ─────────────────────────────────────────────────────────────────────

if [ -n "$AUTHKEY_FILE" ]; then
  KEY_ID="$(basename "$AUTHKEY_FILE" | sed -n 's/^AuthKey_\([A-Z0-9]\{10\}\)\.p8$/\1/p')"
  if [ -n "$KEY_ID" ]; then
    ok "APPSTORE_KEY_ID من اسم الملف: $KEY_ID"
  else
    fail "اسم الملف لازم يكون AuthKey_XXXXXXXXXX.p8 بعشر محارف [A-Z0-9]."
    fail "لا تعيد تسمية الملف — نزّله من آبل باسمه الأصلي."
  fi

  if grep -q 'BEGIN PRIVATE KEY' "$AUTHKEY_FILE"; then
    ok "شكل المفتاح سليم (فيه BEGIN PRIVATE KEY)"
  else
    fail "الملف ما فيه سطر BEGIN PRIVATE KEY — مش مفتاح .p8 صالح."
  fi

  # تنبيه مهم: مفتاح Sign in with Apple ومفتاح App Store Connect الاثنين
  # ملفات .p8 بنفس الشكل تماماً، وما في فحص آلي بيفرّق بينهم. الخلط
  # بينهم بيرجّع خطأ 401 عن الـBundle ID — رسالة مضلّلة بتوديك بعيد.
  warn "تأكد يدوياً إنه مفتاح App Store Connect (Users and Access ← Integrations)"
  warn "مش مفتاح Sign in with Apple — الاثنين .p8 وبيشبهوا بعض، والخلط بينهم"
  warn "بيرجّع خطأ 401 بيبان وكأنه مشكلة بالـBundle ID."
fi

# ─────────────────────────────────────────────────────────────────────
title "إعداد Firebase"
# ─────────────────────────────────────────────────────────────────────

FIREBASE_PLIST="ios/Runner/GoogleService-Info.plist"
if [ -f "$FIREBASE_PLIST" ]; then
  ok "موجود: $FIREBASE_PLIST"
  if command -v plutil >/dev/null 2>&1 || [ -x /usr/libexec/PlistBuddy ]; then
    FB_BUNDLE="$(/usr/libexec/PlistBuddy -c 'Print :BUNDLE_ID' "$FIREBASE_PLIST" 2>/dev/null || true)"
    [ "$FB_BUNDLE" = "$BUNDLE_ID" ] && ok "معرّف الحزمة مطابق" \
      || warn "معرّف الحزمة بالـplist ($FB_BUNDLE) ما بيطابق $BUNDLE_ID"
  fi
else
  warn "ما في $FIREBASE_PLIST محلياً (مستثنى من Git عمداً)."
  warn "بدونه بينزلق التطبيق لوضع AuthStatus.disabled اللي بيفوّت المستخدم"
  warn "على /home بلا تسجيل دخول. وركفلو الرفع بيفشل صراحةً لو غاب."
fi

# ─────────────────────────────────────────────────────────────────────
# ما منطبع ولا سرّ إلا إذا عدّت كل الفحوصات.
# ─────────────────────────────────────────────────────────────────────

if [ "$FAILURES" -gt 0 ]; then
  echo ""
  echo "${RED}${BOLD}فشل $FAILURES فحص — ما انطبع ولا سرّ.${RESET}"
  echo "صلّح المذكور فوق وأعد التشغيل. طباعة أسرار مكسورة بتضيّع دورة بناء كاملة."
  exit 1
fi

title "توليد ملفات base64"

mkdir -p "$OUTPUT_DIR"

# -w 0 مش موجودة على macOS، فمنستعمل tr لحذف الأسطر بدلها — الوركفلو
# بينظّف المسافات كمان، بس الأنضف إنها تطلع نظيفة من هون.
b64() { base64 < "$1" | tr -d '\n'; }

b64 "$P12_FILE" > "$OUTPUT_DIR/IOS_CERT_P12_BASE64.txt"
ok "$OUTPUT_DIR/IOS_CERT_P12_BASE64.txt"

if [ ${#PROFILES[@]} -gt 0 ]; then
  b64 "${PROFILES[0]}" > "$OUTPUT_DIR/IOS_PROFILE_BASE64.txt"
  ok "$OUTPUT_DIR/IOS_PROFILE_BASE64.txt"
  if [ ${#PROFILES[@]} -gt 1 ]; then
    warn "في ${#PROFILES[@]} بروفايلات وانستعمل الأول. التطبيق واحد فبروفايل واحد بيكفي —"
    warn "احذف القديم من $SIGNING_DIR حتى ما تلخبط."
  fi
fi

if [ -f "$FIREBASE_PLIST" ]; then
  b64 "$FIREBASE_PLIST" > "$OUTPUT_DIR/IOS_FIREBASE_PLIST_BASE64.txt"
  ok "$OUTPUT_DIR/IOS_FIREBASE_PLIST_BASE64.txt"
fi

if [ -n "$AUTHKEY_FILE" ]; then
  cp "$AUTHKEY_FILE" "$OUTPUT_DIR/APPSTORE_PRIVATE_KEY.txt"
  ok "$OUTPUT_DIR/APPSTORE_PRIVATE_KEY.txt (محتوى المفتاح كما هو، مش base64)"
fi

# ─────────────────────────────────────────────────────────────────────
title "جدول الأسرار — Settings ← Secrets and variables ← Actions"
# ─────────────────────────────────────────────────────────────────────

echo ""
printf "  %-32s  %s\n" "السرّ" "المصدر"
printf "  %-32s  %s\n" "────" "──────"
printf "  %-32s  %s\n" "IOS_CERT_P12_BASE64"        "$OUTPUT_DIR/IOS_CERT_P12_BASE64.txt"
printf "  %-32s  %s\n" "IOS_CERT_PASSWORD"          "$PASSWORD_FILE (الصق النص كما هو)"
printf "  %-32s  %s\n" "IOS_TEAM_ID"                "${TEAM_ID:-من Apple Developer ← Membership}"
printf "  %-32s  %s\n" "IOS_PROFILE_BASE64"         "$OUTPUT_DIR/IOS_PROFILE_BASE64.txt"
printf "  %-32s  %s\n" "IOS_FIREBASE_PLIST_BASE64"  "$OUTPUT_DIR/IOS_FIREBASE_PLIST_BASE64.txt"
printf "  %-32s  %s\n" "APPSTORE_KEY_ID"            "${KEY_ID:-من اسم ملف AuthKey_*.p8}"
printf "  %-32s  %s\n" "APPSTORE_ISSUER_ID"         "App Store Connect ← Users and Access ← Integrations"
printf "  %-32s  %s\n" "APPSTORE_PRIVATE_KEY"       "${AUTHKEY_FILE:-ملف AuthKey_*.p8}"
printf "  %-32s  %s\n" "GOOGLE_WEB_CLIENT_ID"       "Firebase ← Authentication ← Google (اختياري)"

echo ""
echo "${GREEN}${BOLD}كل الفحوصات عدّت.${RESET}"
echo ""
echo "ملاحظة: ملفات $OUTPUT_DIR فيها مفتاحك الخاص. هي تحت $SIGNING_DIR"
echo "المستثنى من Git، بس احذفها بعد ما تلصق الأسرار:"
echo "  rm -rf $OUTPUT_DIR"
