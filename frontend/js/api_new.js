// API Functions

// Load translations from API
async function loadTranslations(lang) {
  if (translationsCache[lang]) {
    return translationsCache[lang];
  }

  try {
    const response = await fetch(`${API_BASE_URL}/translations/${lang}`);
    if (!response.ok) {
      throw new Error(`HTTP error! status: ${response.status}`);
    }
    const data = await response.json();
    translationsCache[lang] = data.translations;
    return data.translations;
  } catch (error) {
    console.error('Error loading translations:', error);
    return {};
  }
}

let allServices = [];
window.servicesData = []; // Store services globally for the modal

// Load services from API
async function loadServices() {
  try {
    const response = await fetch(`${API_BASE_URL}/services?lang=${currentLanguage}`);
    if (!response.ok) return;

    const data = await response.json();
    const container = document.getElementById('services-container');

    if (data.services.length === 0) {
      container.innerHTML = '<div class="col-span-full text-center py-8 text-gray-500"><p>ไม่มีบริการ</p></div>';
      return;
    }

    // Load slot images
    const slotsResponse = await fetch(`${API_BASE_URL}/image-slots`);
    const slotsData = slotsResponse.ok ? await slotsResponse.json() : { slots: [] };
    const slotImages = {};
    slotsData.slots.forEach(slot => {
      if (slot.assigned) {
        slotImages[slot.name] = slot.assigned.url;
      }
    });

    window.servicesData = data.services;
    window.slotImagesData = slotImages;

    const unitMins = currentLanguage === 'th' ? 'นาที' :
                     currentLanguage === 'en' ? 'min' :
                     currentLanguage === 'zh' ? '分钟' : '분';
    const popularText = currentLanguage === 'th' ? 'ยอดนิยม' :
                        currentLanguage === 'en' ? 'Popular' :
                        currentLanguage === 'zh' ? '热门' : '인기';

    // Check if services are currently expanded (from global state)
    const shouldShowAll = typeof isServicesExpanded !== 'undefined' && isServicesExpanded;

    container.innerHTML = data.services.map((svc, index) => {
      const imageUrl = slotImages[svc.image_slot] || 'https://images.unsplash.com/photo-1544161515-4ab6ce6db874?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80';
      const priceDisplay = svc.promotion_price
        ? `<span class="line-through text-gray-400 mr-2">฿${svc.price_display || svc.price}</span><span class="text-red-500">฿${svc.promotion_price}</span>`
        : `฿${svc.price_display || svc.price}`;

      // Hide services after the first 3, unless expanded
      let cardClass = '';
      if (index >= 3) {
        if (shouldShowAll) {
          cardClass = 'show-service';
        } else {
          cardClass = 'hidden-service';
        }
      }

      return `
        <div class="service-card ${cardClass} bg-thai-cream rounded-2xl overflow-hidden shadow-sm hover:shadow-lg transition-all duration-300 group cursor-pointer" onclick="openServiceModal(${svc.id})">
          <div class="h-48 overflow-hidden relative">
            <img src="${imageUrl}" alt="${svc.title}" class="w-full h-full object-cover group-hover:scale-110 transition duration-500">
            ${svc.promotion_text ? `<div class="absolute top-2 right-2 bg-red-500 text-white text-xs px-2 py-1 rounded">${svc.promotion_text}</div>` : ''}
          </div>
          <div class="p-6">
            <div class="flex justify-between items-start mb-4">
              <h3 class="text-xl font-bold text-gray-800 group-hover:text-thai-primary transition">${svc.title}</h3>
              ${svc.is_popular ? `<span class="bg-thai-light text-thai-primary text-sm font-semibold px-3 py-1 rounded-full">${popularText}</span>` : ''}
            </div>
            <p class="text-gray-600 text-sm mb-6 line-clamp-2">${svc.description || ''}</p>
            <div class="flex justify-between items-center border-t pt-4">
              <div class="text-gray-500 text-sm"><i class="fa-regular fa-clock mr-1"></i> ${svc.duration || '-'} ${unitMins}</div>
              <div class="text-thai-primary font-bold text-lg">${priceDisplay}</div>
            </div>
          </div>
        </div>
      `;
    }).join('');

    // Update button visibility based on current state
    const showAllBtn = document.getElementById('show-all-services-btn');
    const showLessBtn = document.getElementById('show-less-services-btn');
    if (showAllBtn && showLessBtn) {
      if (shouldShowAll) {
        showAllBtn.classList.add('hidden');
        showLessBtn.classList.remove('hidden');
      } else {
        showAllBtn.classList.remove('hidden');
        showLessBtn.classList.add('hidden');
      }
    }

    // Populate dropdown in booking form
    const serviceSelect = document.getElementById('service_type');
    if (serviceSelect) {
      // Keep the first default option
      const defaultOption = serviceSelect.options[0];
      serviceSelect.innerHTML = '';
      serviceSelect.appendChild(defaultOption);
      
      data.services.forEach(svc => {
        const option = document.createElement('option');
        option.value = svc.title_th; // Always send Thai text to backend/Telegram
        option.textContent = svc.title; // Display in user's selected language
        serviceSelect.appendChild(option);
      });
    }

    // Initialize toggle functionality after services are loaded
    if (typeof initToggleServices === 'function') {
      initToggleServices();
    }

  } catch (error) {
    console.error('Error loading services:', error);
  }
}

// Load slot images
async function loadSlotImages() {
  try {
    const response = await fetch(`${API_BASE_URL}/image-slots`);
    if (!response.ok) return;

    const data = await response.json();

    const slotToElementMap = {
      'about_image': 'img-about',
      'logo': 'img-logo'
    };

    data.slots.forEach(slot => {
      if (slot.name === 'hero_background' && slot.assigned) {
        document.documentElement.style.setProperty('--hero-bg-url', `url('${slot.assigned.url}')`);
      } else if (slot.name === 'logo' && slot.assigned) {
        const logoImg = document.getElementById('img-logo');
        const logoIcon = document.getElementById('logo-icon-fallback');
        if (logoImg) {
          logoImg.src = slot.assigned.url;
          logoImg.classList.remove('hidden');
        }
        if (logoIcon) {
          logoIcon.classList.add('hidden');
        }
      } else if (slot.assigned && slotToElementMap[slot.name]) {
        const imgElement = document.getElementById(slotToElementMap[slot.name]);
        if (imgElement) {
          imgElement.src = slot.assigned.url;
        }
      }
    });
  } catch (error) {
    console.error('Error loading slot images:', error);
  }
}

// Load QR Codes from Image Slots
async function loadQRCodes(lang) {
  try {
    // Load Image Slots
    const response = await fetch(`${API_BASE_URL}/image-slots`);
    if (!response.ok) {
      console.error('Failed to load image slots for QR codes');
      return;
    }

    const data = await response.json();
    const slots = data.slots || [];

    // Load LINE QR Code from qr_line slot
    const lineSlot = slots.find(s => s.name === 'qr_line');
    const lineImg = document.getElementById('qrcode-line-display');
    const lineContainer = document.getElementById('qrcode-line-container');

    if (lineSlot && lineSlot.assigned && lineSlot.assigned.url) {
      if (lineImg && lineContainer) {
        lineImg.src = lineSlot.assigned.url;
        lineImg.alt = lineSlot.assigned.alt_text || 'LINE QR Code';
        lineImg.onload = () => lineContainer.classList.remove('hidden');
        lineImg.onerror = () => lineContainer.classList.add('hidden');
      }
    } else {
      lineContainer?.classList.add('hidden');
    }

    // Load WeChat QR Code from qr_wechat slot
    const wechatSlot = slots.find(s => s.name === 'qr_wechat');
    const wechatImg = document.getElementById('qrcode-wechat-display');
    const wechatContainer = document.getElementById('qrcode-wechat-container');

    if (wechatSlot && wechatSlot.assigned && wechatSlot.assigned.url) {
      if (wechatImg && wechatContainer) {
        wechatImg.src = wechatSlot.assigned.url;
        wechatImg.alt = wechatSlot.assigned.alt_text || 'WeChat QR Code';
        wechatImg.onload = () => wechatContainer.classList.remove('hidden');
        wechatImg.onerror = () => wechatContainer.classList.add('hidden');
      }
    } else {
      wechatContainer?.classList.add('hidden');
    }
  } catch (error) {
    console.error('Error loading QR codes:', error);
  }
}

// Load Google Map
async function loadGoogleMap() {
  try {
    const response = await fetch(`${API_BASE_URL}/settings/google_map_link`);
    if (response.ok) {
      const data = await response.json();
      const mapLink = data.value;

      if (mapLink) {
        let embedUrl = mapLink;

        if (mapLink.includes('goo.gl') || mapLink.includes('maps.app.goo.gl')) {
          let address = translationsCache[currentLanguage]?.['txt_address'] || '';
          if (address) {
            embedUrl = `https://www.google.com/maps?q=${encodeURIComponent(address)}&output=embed`;
          }
        } else if (mapLink.includes('google.com/maps') && !mapLink.includes('embed')) {
          const placeMatch = mapLink.match(/place\/([^\/\?]+)/);
          const coordMatch = mapLink.match(/@([0-9.-]+),([0-9.-]+)/);

          if (placeMatch) {
            const placeName = decodeURIComponent(placeMatch[1].replace(/\+/g, ' '));
            embedUrl = `https://www.google.com/maps?q=${encodeURIComponent(placeName)}&output=embed`;
          } else if (coordMatch) {
            embedUrl = `https://www.google.com/maps?q=${coordMatch[1]},${coordMatch[2]}&output=embed`;
          }
        }

        if (!embedUrl.includes('embed') && !embedUrl.includes('output=embed')) {
          const separator = embedUrl.includes('?') ? '&' : '?';
          embedUrl = `${embedUrl}${separator}output=embed`;
        }

        document.getElementById('google-map-iframe').src = embedUrl;
        document.getElementById('google-map-iframe').classList.remove('hidden');
        document.getElementById('map-placeholder').classList.add('hidden');
      }
    }
  } catch (error) {
    console.error('Error loading Google Map:', error);
  }
}

// Load social links
async function loadSocialLinks() {
  try {
    const response = await fetch(`${API_BASE_URL}/settings`);

    if (response.ok) {
      const data = await response.json();
      const settings = data.settings || [];

      const platforms = ['facebook', 'instagram', 'line', 'wechat', 'douyin', 'whatsapp', 'youtube'];

      platforms.forEach(platform => {
        const enabledSetting = settings.find(s => s.setting_key === `social_${platform}_enabled`);
        const urlSetting = settings.find(s => s.setting_key === `social_${platform}_url`);

        const socialLink = document.getElementById(`social-${platform}`);

        if (socialLink) {
          const isEnabled = enabledSetting && enabledSetting.setting_value === 'true';
          const url = urlSetting ? urlSetting.setting_value : '';

          if (isEnabled && url) {
            let finalUrl = url;
            if (platform === 'whatsapp' && !url.startsWith('http')) {
              finalUrl = `https://wa.me/${url.replace(/[^0-9]/g, '')}`;
            }

            socialLink.href = finalUrl;
            socialLink.classList.remove('hidden');
          } else {
            socialLink.classList.add('hidden');
          }
        }
      });
    }
  } catch (error) {
    console.error('Error loading social links:', error);
  }
}

// Load about content
async function loadAboutContent(lang) {
  try {
    const response = await fetch(`${API_BASE_URL}/about/${lang}`);
    if (!response.ok) return;

    const data = await response.json();
    let content = data.content;

    if (!content || content.trim() === '') return;

    const parser = new DOMParser();
    const doc = parser.parseFromString(`<div>${content}</div>`, 'text/html');

    const h1 = doc.querySelector('h1');
    const h2s = doc.querySelectorAll('h2');
    const paragraphs = doc.querySelectorAll('p');
    const listItems = doc.querySelectorAll('li');

    if (h1) {
      const aboutTitle = document.getElementById('about-title');
      if (aboutTitle) aboutTitle.textContent = h1.textContent.trim();
    }

    if (paragraphs.length > 0) {
      const aboutContent1 = document.getElementById('about-content-1');
      if (aboutContent1) aboutContent1.textContent = paragraphs[0].textContent.trim();
    }

    if (h2s.length > 0) {
      const aboutHeader2 = document.getElementById('about-header-2');
      if (aboutHeader2) {
        aboutHeader2.textContent = h2s[0].textContent.trim();
        aboutHeader2.style.display = 'block';
      }
    }

    if (paragraphs.length > 1) {
      const aboutContent2 = document.getElementById('about-content-2');
      if (aboutContent2) {
        aboutContent2.textContent = paragraphs[1].textContent.trim();
        aboutContent2.style.display = 'block';
      }
    }

    if (listItems.length >= 1) {
      const point1 = document.querySelector('[data-i18n="about_point_1"]');
      if (point1) point1.textContent = listItems[0].textContent.trim();
    }
    if (listItems.length >= 2) {
      const point2 = document.querySelector('[data-i18n="about_point_2"]');
      if (point2) point2.textContent = listItems[1].textContent.trim();
    }
    if (listItems.length >= 3) {
      const point3 = document.querySelector('[data-i18n="about_point_3"]');
      if (point3) point3.textContent = listItems[2].textContent.trim();
    }
  } catch (error) {
    console.error('Error loading about content:', error);
  }
}

// Load gallery images from image slots
async function loadGalleryImages() {
  try {
    const response = await fetch(`${API_BASE_URL}/image-slots`);
    if (!response.ok) return [];

    const data = await response.json();
    const galleryImages = [];

    // Get images from about_gallery_1 to about_gallery_5 slots
    for (let i = 1; i <= 5; i++) {
      const slot = data.slots.find(s => s.name === `about_gallery_${i}`);
      if (slot && slot.assigned && slot.assigned.url) {
        galleryImages.push({
          url: slot.assigned.url,
          alt: slot.assigned.alt_text || `Gallery image ${i}`
        });
      }
    }

    return galleryImages;
  } catch (error) {
    console.error('Error loading gallery images:', error);
    return [];
  }
}

// Submit booking form
async function handleBookingSubmit(event) {
  event.preventDefault();

  const form = event.target;
  const submitBtn = document.getElementById('submit-btn');
  const successDiv = document.getElementById('booking-success');
  const errorDiv = document.getElementById('booking-error');
  const successMessage = document.getElementById('success-message');
  const errorMessage = document.getElementById('error-message');

  successDiv.classList.add('hidden');
  errorDiv.classList.add('hidden');

  const formData = {
    full_name: document.getElementById('full_name').value.trim(),
    phone_number: document.getElementById('phone_number').value.trim(),
    service_type: document.getElementById('service_type').value,
    booking_date: document.getElementById('booking_date').value,
    booking_time: document.getElementById('booking_time').value,
    notes: document.getElementById('notes').value.trim()
  };

  const translations = translationsCache[currentLanguage] || {};
  let serviceName = formData.service_type;

  if (translations[formData.service_type]) {
    serviceName = translations[formData.service_type];
  }

  submitBtn.disabled = true;
  const loadingText = translations['booking_loading'] || 'กำลังส่งข้อมูล...';
  submitBtn.innerHTML = `<i class="fa-solid fa-spinner fa-spin mr-2"></i>${loadingText}`;

  try {
    const response = await fetch(`${API_BASE_URL}/bookings`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({
        full_name: formData.full_name,
        phone_number: formData.phone_number,
        service_type: serviceName,
        booking_date: formData.booking_date,
        booking_time: formData.booking_time,
        notes: formData.notes || null
      })
    });

    const data = await response.json();

    if (response.ok) {
      successMessage.textContent = translations['booking_success'] ||
        `จองคิวสำเร็จ! เราจะติดต่อกลับไปที่ ${formData.phone_number} ในเร็วๆ นี้`;
      successDiv.classList.remove('hidden');

      form.reset();
      setMinDate();

      successDiv.scrollIntoView({ behavior: 'smooth', block: 'nearest' });
    } else {
      const errorMsg = data.message || data.error ||
        translations['booking_error'] || 'เกิดข้อผิดพลาด กรุณาลองใหม่อีกครั้ง';
      errorMessage.textContent = errorMsg;
      errorDiv.classList.remove('hidden');
      errorDiv.scrollIntoView({ behavior: 'smooth', block: 'nearest' });
    }
  } catch (error) {
    console.error('Error submitting booking:', error);
    const errorMsg = translations['booking_error'] || 'ไม่สามารถเชื่อมต่อกับเซิร์ฟเวอร์ได้ กรุณาลองใหม่อีกครั้ง';
    errorMessage.textContent = errorMsg;
    errorDiv.classList.remove('hidden');
    errorDiv.scrollIntoView({ behavior: 'smooth', block: 'nearest' });
  } finally {
    submitBtn.disabled = false;
    submitBtn.textContent = translations['btn_confirm_booking'] || 'ยืนยันการจอง';
  }
}

// Modal Functions
function openServiceModal(serviceId) {
    const service = window.servicesData.find(s => s.id === serviceId);
    if (!service) return;

    const modal = document.getElementById('service-modal');
    const backdrop = document.getElementById('service-modal-backdrop');
    const content = document.getElementById('service-modal-content');
    
    // Populate Data
    document.getElementById('modal-service-title').textContent = service.title;
    document.getElementById('modal-service-desc').textContent = service.description || '';
    
    // Duration
    const unitMins = currentLanguage === 'th' ? 'นาที' :
                     currentLanguage === 'en' ? 'min' :
                     currentLanguage === 'zh' ? '分钟' : '분';
    document.getElementById('modal-service-duration').textContent = `${service.duration || '-'} ${unitMins}`;
    
    // Price
    const priceDisplay = service.promotion_price
        ? `<span class="line-through text-gray-400 mr-2 text-sm">฿${service.price_display || service.price}</span><span class="text-red-500">฿${service.promotion_price}</span>`
        : `฿${service.price_display || service.price}`;
    document.getElementById('modal-service-price').innerHTML = priceDisplay;
    
    // Image
    const slotImages = window.slotImagesData || {};
    const imageUrl = slotImages[service.image_slot] || 'https://images.unsplash.com/photo-1544161515-4ab6ce6db874?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80';
    document.getElementById('modal-service-image').src = imageUrl;
    
    // Promo Text
    const promoEl = document.getElementById('modal-service-promo');
    if (service.promotion_text) {
        promoEl.textContent = service.promotion_text;
        promoEl.classList.remove('hidden');
    } else {
        promoEl.classList.add('hidden');
    }
    
    // Popular Tag
    const popularEl = document.getElementById('modal-service-popular');
    if (service.is_popular) {
        popularEl.classList.remove('hidden');
    } else {
        popularEl.classList.add('hidden');
    }
    
    // Book Button
    const bookBtn = document.getElementById('modal-book-btn');
    bookBtn.onclick = () => bookServiceFromModal(service.title_th);
    
    // Show Modal with Animation
    modal.style.display = 'flex';
    
    // Use inline styles to ensure it works even if Tailwind classes are missing
    backdrop.style.opacity = '0';
    content.style.opacity = '0';
    content.style.transform = 'scale(0.95)';
    
    // Small delay to allow display:flex to apply before animating opacity
    setTimeout(() => {
        backdrop.style.transition = 'opacity 0.3s ease';
        content.style.transition = 'all 0.3s ease';
        
        backdrop.style.opacity = '1';
        content.style.opacity = '1';
        content.style.transform = 'scale(1)';
    }, 10);
    
    // Prevent body scrolling
    document.body.style.overflow = 'hidden';
}

function closeServiceModal() {
    const modal = document.getElementById('service-modal');
    const backdrop = document.getElementById('service-modal-backdrop');
    const content = document.getElementById('service-modal-content');
    
    // Animate out
    backdrop.style.opacity = '0';
    content.style.opacity = '0';
    content.style.transform = 'scale(0.95)';
    
    // Hide after animation finishes
    setTimeout(() => {
        modal.style.display = 'none';
        document.body.style.overflow = '';
    }, 300);
}

function bookServiceFromModal(serviceTitleTh) {
    closeServiceModal();
    
    // Find the select element
    const serviceSelect = document.getElementById('service_type');
    if (serviceSelect) {
        // Set the value (which is title_th)
        serviceSelect.value = serviceTitleTh;
        serviceSelect.dispatchEvent(new Event('change'));
    }
    
    // Scroll smoothly to booking form
    const bookingSection = document.getElementById('booking');
    if (bookingSection) {
        bookingSection.scrollIntoView({ behavior: 'smooth' });
    }
}
