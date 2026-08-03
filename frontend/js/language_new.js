// Language Management

async function changeLanguage(lang) {
  currentLanguage = lang;

  // Show loading state
  document.body.classList.add('loading');

  try {
    // Load translations from API
    const translations = await loadTranslations(lang);

    // Load dynamic content
    await Promise.all([
      loadQRCodes(lang),
      loadGoogleMap(),
      loadSocialLinks(),
      loadServices()
    ]);

    // Update all elements with 'data-i18n' attribute
    document.querySelectorAll('[data-i18n]').forEach(element => {
      const key = element.getAttribute('data-i18n');
      if (translations[key]) {
        if (element.tagName === 'INPUT' || element.tagName === 'TEXTAREA') {
          element.placeholder = translations[key];
        } else if (element.tagName === 'OPTION') {
          element.textContent = translations[key];
        } else {
          element.innerHTML = translations[key];
        }
      }
    });

    // Load about content (overrides default text)
    await loadAboutContent(lang);

    // Sync selectors
    const desktopSelector = document.getElementById('lang-selector-desktop');
    const mobileSelector = document.getElementById('lang-selector-mobile');
    if (desktopSelector) desktopSelector.value = lang;
    if (mobileSelector) mobileSelector.value = lang;

    // Change font family
    const fontMap = {
      'th': "'Prompt', sans-serif",
      'zh': "'Noto Sans SC', sans-serif",
      'ko': "'Noto Sans KR', sans-serif",
      'ja': "'Noto Sans JP', sans-serif"
    };
    document.body.style.fontFamily = fontMap[lang] || "'Prompt', sans-serif";

    // Save preference
    localStorage.setItem('preferredLanguage', lang);
  } catch (error) {
    console.error('Error changing language:', error);
  } finally {
    // Remove loading state
    document.body.classList.remove('loading');
  }
}
