// UI Interactions

// Mobile menu toggle
function initMobileMenu() {
  const btn = document.getElementById('mobile-menu-btn');
  const menu = document.getElementById('mobile-menu');

  if (btn && menu) {
    btn.addEventListener('click', () => {
      menu.classList.toggle('hidden');
    });

    // Close menu when a link is clicked
    const links = menu.querySelectorAll('a');
    links.forEach(link => {
      link.addEventListener('click', () => {
        menu.classList.add('hidden');
      });
    });
  }
}

// Sticky navbar effect
function initStickyNavbar() {
  window.addEventListener('scroll', () => {
    const navbar = document.getElementById('navbar');
    if (navbar) {
      if (window.scrollY > 10) {
        navbar.classList.add('shadow-md');
      } else {
        navbar.classList.remove('shadow-md');
      }
    }
  });
}

// Set minimum date and dynamic time limits for booking
function setMinDate() {
  const today = new Date();
  // Adjust for local timezone to get correct YYYY-MM-DD
  today.setMinutes(today.getMinutes() - today.getTimezoneOffset());
  const todayStr = today.toISOString().split('T')[0];
  
  const dateInput = document.getElementById('booking_date');
  const timeInput = document.getElementById('booking_time');
  
  if (dateInput) {
    dateInput.setAttribute('min', todayStr);
    
    // Dynamically update time limits when date changes
    dateInput.addEventListener('change', updateTimeLimits);
  }
  
  function updateTimeLimits() {
    if (!timeInput || !dateInput.value) return;
    
    const selectedDate = dateInput.value;
    const now = new Date();
    
    // Clear existing options except placeholder
    timeInput.innerHTML = '<option value="" data-i18n="opt_time">เลือกเวลา...</option>';
    
    // Re-apply translation if language is already loaded
    if (typeof currentLanguage !== 'undefined' && typeof translationsCache !== 'undefined' && translationsCache[currentLanguage]) {
        const translatedText = translationsCache[currentLanguage]['opt_time'];
        if (translatedText) {
            timeInput.querySelector('option').textContent = translatedText;
        }
    }
    
    // If booking for today, add 30 min buffer for minimum time
    let minTimeStr = "00:00";
    if (selectedDate === todayStr) {
      now.setMinutes(now.getMinutes() + 30);
      const currentHour = now.getHours().toString().padStart(2, '0');
      const currentMinute = now.getMinutes().toString().padStart(2, '0');
      minTimeStr = `${currentHour}:${currentMinute}`;
    }
    
    // Generate times from 10:00 to 22:30
    for (let h = 10; h <= 22; h++) {
      for (let m = 0; m < 60; m += 30) {
        if (h === 22 && m > 30) continue; // Stop at 22:30
        
        const hStr = h.toString().padStart(2, '0');
        const mStr = m.toString().padStart(2, '0');
        const timeVal = `${hStr}:${mStr}`;
        
        if (timeVal >= minTimeStr || selectedDate !== todayStr) {
          const opt = document.createElement('option');
          opt.value = timeVal;
          opt.textContent = timeVal;
          timeInput.appendChild(opt);
        }
      }
    }
  }
  
  // Initialize limits on load
  if (dateInput && timeInput) {
    updateTimeLimits();
  }
}

// Handle booking form submission
async function handleBookingSubmit(e) {
  e.preventDefault();
  
  const submitBtn = document.getElementById('submit-btn');
  const errorDiv = document.getElementById('booking-error');
  const originalBtnText = submitBtn.innerHTML; // FIX: Define originalBtnText before changing it
  
  // Disable button during submission
  submitBtn.disabled = true;
  submitBtn.innerHTML = '<i class="fa-solid fa-spinner fa-spin mr-2"></i> กำลังประมวลผล...';
  if (errorDiv) errorDiv.classList.add('hidden');
  
  // Get form data
  const serviceSelect = document.getElementById('service_type');
  const formData = {
      full_name: document.getElementById('full_name').value,
      phone_number: document.getElementById('phone_number').value,
      service_type: serviceSelect.value,
      duration: document.getElementById('duration').value,
      pax: document.getElementById('pax').value,
      booking_date: document.getElementById('booking_date').value,
      booking_time: document.getElementById('booking_time').value,
      notes: document.getElementById('notes').value
  };
  
  // Fallback check just in case browser doesn't block it
  if (formData.booking_time < "10:00" || formData.booking_time > "22:30") {
      alert("กรุณาเลือกเวลาในช่วงทำการ 10:00 - 22:30 น.");
      submitBtn.disabled = false;
      submitBtn.innerHTML = originalBtnText;
      return;
  }
  
  try {
      const response = await fetch('/api/bookings', {
          method: 'POST',
          headers: {
              'Content-Type': 'application/json'
          },
          body: JSON.stringify(formData)
      });
      
      const data = await response.json();
      
      if (response.ok) {
          // Track conversion with GTM (dataLayer)
          window.dataLayer = window.dataLayer || [];
          window.dataLayer.push({
              'event': 'booking_success',
              'service_type': formData.service_type
          });

          // Track conversion with Google Ads (gtag.js)
          if (typeof gtag === 'function') {
              gtag('event', 'conversion', {'send_to': 'AW-18361749668/_3I8CP_m6docEKShyLNE'});
          }

          // Show custom success modal with inline styles to ensure it renders correctly
          const modalHtml = `
            <div id="success-modal" style="position: fixed; inset: 0; z-index: 9999; display: flex; align-items: center; justify-content: center; background-color: rgba(0,0,0,0.5); backdrop-filter: blur(4px); padding: 1rem;">
              <div style="background-color: white; border-radius: 1rem; box-shadow: 0 20px 25px -5px rgba(0,0,0,0.1), 0 10px 10px -5px rgba(0,0,0,0.04); max-width: 24rem; width: 100%; padding: 1.5rem; text-align: center;">
                <div style="width: 4rem; height: 4rem; background-color: #d1fae5; border-radius: 9999px; display: flex; align-items: center; justify-content: center; margin: 0 auto 1rem auto;">
                  <i class="fa-solid fa-check" style="font-size: 1.875rem; color: #10b981;"></i>
                </div>
                <h3 style="font-size: 1.25rem; line-height: 1.75rem; font-weight: 700; color: #1f2937; margin-bottom: 0.5rem;">Booking Successful!</h3>
                <p style="color: #4b5563; margin-bottom: 1.5rem;">We will contact you shortly at ${formData.phone_number} to confirm your booking.</p>
                <button onclick="document.getElementById('success-modal').remove()" style="width: 100%; background-color: #6B4423; color: white; font-weight: 700; padding: 0.75rem; border-radius: 0.5rem; transition: background-color 0.3s;" onmouseover="this.style.backgroundColor='#4A2F18'" onmouseout="this.style.backgroundColor='#6B4423'">
                  OK
                </button>
              </div>
            </div>
          `;
          document.body.insertAdjacentHTML('beforeend', modalHtml);
          
          document.getElementById('booking-form').reset();
      } else {
          throw new Error(data.error || 'เกิดข้อผิดพลาดในการจองคิว');
      }
  } catch (error) {
      alert(error.message);
  } finally {
      submitBtn.disabled = false;
      submitBtn.innerHTML = 'จองคิว';
  }
}

// Global state for services toggle
let isServicesExpanded = false;

// Toggle services visibility
function initToggleServices() {
  const showAllBtn = document.getElementById('show-all-services-btn');
  const showLessBtn = document.getElementById('show-less-services-btn');

  if (showAllBtn && showLessBtn) {
    // Show All button click handler
    showAllBtn.addEventListener('click', () => {
      const hiddenServices = document.querySelectorAll('.service-card.hidden-service');

      // Show hidden services with stagger animation
      hiddenServices.forEach((card, index) => {
        setTimeout(() => {
          card.classList.remove('hidden-service');
          card.classList.add('show-service');
        }, index * 100);
      });

      // Toggle button visibility
      showAllBtn.classList.add('hidden');
      showLessBtn.classList.remove('hidden');

      isServicesExpanded = true;
    });

    // Show Less button click handler
    showLessBtn.addEventListener('click', () => {
      const visibleServices = document.querySelectorAll('.service-card.show-service');

      // Hide services with stagger animation
      visibleServices.forEach((card, index) => {
        setTimeout(() => {
          card.classList.remove('show-service');
          card.classList.add('hidden-service');
        }, index * 100);
      });

      // Toggle button visibility
      showLessBtn.classList.add('hidden');
      showAllBtn.classList.remove('hidden');

      isServicesExpanded = false;

      // Smooth scroll to services section after animation
      setTimeout(() => {
        document.getElementById('services')?.scrollIntoView({ behavior: 'smooth', block: 'start' });
      }, 600);
    });
  }
}

// Gallery Slider
function initGallerySlider() {
  let currentSlide = 0;
  let slides = [];
  let dots = [];
  let autoPlayInterval = null;

  const slidesContainer = document.getElementById('gallery-slides');
  const dotsContainer = document.getElementById('gallery-dots');
  const prevBtn = document.querySelector('.gallery-prev');
  const nextBtn = document.querySelector('.gallery-next');

  // Show specific slide
  function showSlide(index) {
    if (slides.length === 0) return;

    // Remove active class from all
    slides.forEach(slide => slide.classList.remove('active'));
    dots.forEach(dot => dot.classList.remove('active'));

    // Calculate new index (loop around)
    currentSlide = (index + slides.length) % slides.length;

    // Add active class to current
    slides[currentSlide].classList.add('active');
    if (dots[currentSlide]) {
      dots[currentSlide].classList.add('active');
    }
  }

  // Next slide
  function nextSlide() {
    showSlide(currentSlide + 1);
  }

  // Previous slide
  function prevSlide() {
    showSlide(currentSlide - 1);
  }

  // Start auto-play
  function startAutoPlay() {
    stopAutoPlay();
    autoPlayInterval = setInterval(nextSlide, 5000); // Change every 5 seconds
  }

  // Stop auto-play
  function stopAutoPlay() {
    if (autoPlayInterval) {
      clearInterval(autoPlayInterval);
      autoPlayInterval = null;
    }
  }

  // Load and render gallery images
  async function loadGallery() {
    const images = await loadGalleryImages();

    if (images.length === 0) {
      console.log('No gallery images found, keeping default image');
      return;
    }

    // Clear existing content
    slidesContainer.innerHTML = '';
    dotsContainer.innerHTML = '';

    // Create slides
    images.forEach((img, index) => {
      const slide = document.createElement('img');
      slide.src = img.url;
      slide.alt = img.alt;
      slide.className = `gallery-slide${index === 0 ? ' active' : ''}`;
      slidesContainer.appendChild(slide);

      // Create dot
      const dot = document.createElement('span');
      dot.className = `gallery-dot${index === 0 ? ' active' : ''}`;
      dot.dataset.slide = index;
      dot.addEventListener('click', () => {
        showSlide(index);
        stopAutoPlay();
        startAutoPlay();
      });
      dotsContainer.appendChild(dot);
    });

    // Update references
    slides = Array.from(slidesContainer.querySelectorAll('.gallery-slide'));
    dots = Array.from(dotsContainer.querySelectorAll('.gallery-dot'));

    // Start auto-play
    if (slides.length > 1) {
      startAutoPlay();
    }
  }

  // Event listeners for navigation buttons
  if (prevBtn) {
    prevBtn.addEventListener('click', () => {
      prevSlide();
      stopAutoPlay();
      startAutoPlay();
    });
  }

  if (nextBtn) {
    nextBtn.addEventListener('click', () => {
      nextSlide();
      stopAutoPlay();
      startAutoPlay();
    });
  }

  // Pause on hover
  const sliderWrapper = document.querySelector('.gallery-slider-wrapper');
  if (sliderWrapper) {
    sliderWrapper.addEventListener('mouseenter', stopAutoPlay);
    sliderWrapper.addEventListener('mouseleave', () => {
      if (slides.length > 1) startAutoPlay();
    });
  }

  // Touch/Swipe support for mobile
  let touchStartX = 0;
  let touchEndX = 0;

  if (sliderWrapper) {
    sliderWrapper.addEventListener('touchstart', (e) => {
      touchStartX = e.changedTouches[0].screenX;
    }, { passive: true });

    sliderWrapper.addEventListener('touchend', (e) => {
      touchEndX = e.changedTouches[0].screenX;
      const diff = touchStartX - touchEndX;

      if (Math.abs(diff) > 50) {
        if (diff > 0) {
          nextSlide(); // Swipe left
        } else {
          prevSlide(); // Swipe right
        }
        stopAutoPlay();
        startAutoPlay();
      }
    }, { passive: true });
  }

  // Load gallery images
  loadGallery();
}

// Initialize all UI interactions
function initUI() {
  initMobileMenu();
  initStickyNavbar();
  setMinDate();

  // Attach booking form submit handler
  const bookingForm = document.getElementById('booking-form');
  if (bookingForm) {
    bookingForm.addEventListener('submit', handleBookingSubmit);
  }
}
