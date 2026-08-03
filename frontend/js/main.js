// Main Application Initialization

document.addEventListener('DOMContentLoaded', async () => {
  console.log('🚀 Initializing Thai Massage Website...');

  // Initialize UI components
  initUI();

  // Load images from Media Library
  await loadSlotImages();

  // Initialize gallery slider
  initGallerySlider();

  // Load services from API
  await loadServices();

  // Get saved language preference or default to Thai
  const savedLang = localStorage.getItem('preferredLanguage') || 'th';

  // Set selectors to saved language
  const desktopSelector = document.getElementById('lang-selector-desktop');
  const mobileSelector = document.getElementById('lang-selector-mobile');
  if (desktopSelector) desktopSelector.value = savedLang;
  if (mobileSelector) mobileSelector.value = savedLang;

  // Load and apply translations
  await changeLanguage(savedLang);

  console.log('✅ Application initialized successfully');
});
