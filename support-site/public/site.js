const config = window.THIMMAH_CONFIG || {};

const year = document.querySelector('[data-year]');
if (year) year.textContent = new Date().getFullYear();

if (config.siteUrl) {
  const canonical = document.querySelector('link[rel="canonical"]');
  if (canonical) canonical.href = `${config.siteUrl.replace(/\/$/, '')}${location.pathname}`;
}

for (const element of document.querySelectorAll('[data-support-email]')) {
  if (config.supportEmail) {
    element.href = `mailto:${config.supportEmail}`;
    element.textContent = config.supportEmail;
  }
}

const platformMap = {
  ios: 'appStoreUrl',
  android: 'googlePlayUrl',
  'windows-x64': 'windowsX64Url',
  'windows-arm64': 'windowsArm64Url',
  'mac-intel': 'macIntelUrl',
  'mac-silicon': 'macAppleSiliconUrl',
  linux: 'linuxUrl'
};

for (const [key, configuredKey] of Object.entries(platformMap)) {
  const link = document.querySelector(`[data-platform-link="${key}"]`);
  if (!link) continue;

  const targetUrl = config[configuredKey];
  if (targetUrl) {
    link.href = targetUrl;
    link.removeAttribute('aria-disabled');
    link.textContent = link.dataset.defaultLabel || link.textContent;
  } else {
    link.href = '#';
    link.setAttribute('aria-disabled', 'true');
    if (!link.dataset.defaultLabel) link.dataset.defaultLabel = link.textContent;
    link.textContent = 'قريبًا';
  }
}

const platformButtons = document.querySelectorAll('.platform-btn');
const platformPanels = document.querySelectorAll('[data-platform-panel]');

for (const button of platformButtons) {
  button.addEventListener('click', () => {
    const nextPlatform = button.dataset.platform;

    for (const item of platformButtons) {
      item.classList.toggle('is-active', item === button);
    }

    for (const panel of platformPanels) {
      panel.classList.toggle('hidden', panel.dataset.platformPanel !== nextPlatform);
    }
  });
}