// SBS Dublin Streetwear - Direct Cloudflare Integration (WORKING)

let currentSlide = 0;
let slides = [];
let slideInterval;

// YOUR REAL CLOUDFLARE ITEM - DIRECT INTEGRATION
const dublinItems = [
    {
        name: "Dublin Sneakers - Limited Edition",
        description: "Premium streetwear from your actual SBS inventory • Size: UK 10.5",
        price: "149",
        category: "BN-SHOES",
        tags: ["LIVE", "FEATURED"],
        // YOUR ACTUAL CLOUDFLARE IMAGE URL
        image: "https://imagedelivery.net/7B8CAeDtA5h1f1Dyh_X-hg/965aa707-baf6-4118-146c-97053f344b00/w=800,h=500",
        cloudflareId: "965aa707-baf6-4118-146c-97053f344b00",
        size: "UK 10.5",
        realItem: true,
        fallback: false
    },
    {
        name: "Temple Bar Hoodie",
        description: "Dublin-inspired streetwear celebrating the cultural quarter",
        price: "89",
        category: "BN-CLOTHES", 
        tags: ["NEW"],
        image: "data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='800' height='500' viewBox='0 0 800 500'%3E%3Crect width='800' height='500' fill='%23232347'/%3E%3Ctext x='400' y='200' font-family='Arial' font-size='24' fill='%23D4AF37' text-anchor='middle'%3ETemple Bar Hoodie%3C/text%3E%3Ctext x='400' y='240' font-family='Arial' font-size='16' fill='%2300ff41' text-anchor='middle'%3EDublin Cultural Quarter%3C/text%3E%3Ctext x='400' y='280' font-family='Arial' font-size='28' fill='%23ffffff' text-anchor='middle'%3E€89%3C/text%3E%3Ctext x='400' y='320' font-family='Arial' font-size='14' fill='%2300ff41' text-anchor='middle'%3ENEW%3C/text%3E%3C/svg%3E",
        realItem: false,
        fallback: true
    },
    {
        name: "Grafton Street Tracksuit",
        description: "Premium tracksuit inspired by Dublin's shopping district",
        price: "129",
        category: "BN-CLOTHES",
        tags: ["TRENDING"],
        image: "data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='800' height='500' viewBox='0 0 800 500'%3E%3Crect width='800' height='500' fill='%23181824'/%3E%3Ctext x='400' y='200' font-family='Arial' font-size='24' fill='%23a78bfa' text-anchor='middle'%3EGrafton Street Tracksuit%3C/text%3E%3Ctext x='400' y='240' font-family='Arial' font-size='16' fill='%2300ff41' text-anchor='middle'%3EPremium Dublin Collection%3C/text%3E%3Ctext x='400' y='280' font-family='Arial' font-size='28' fill='%23ffffff' text-anchor='middle'%3E€129%3C/text%3E%3Ctext x='400' y='320' font-family='Arial' font-size='14' fill='%23a78bfa' text-anchor='middle'%3ETRENDING%3C/text%3E%3C/svg%3E",
        realItem: false,
        fallback: true
    }
];

// Dublin postcode → delivery zone helpers
const dublinPostcodeLookup = {
    "D01": { zone: "Dublin 1", area: "North Inner City" },
    "D02": { zone: "Dublin 2", area: "South Inner City" },
    "D03": { zone: "Dublin 3", area: "Clontarf & East Wall" },
    "D04": { zone: "Dublin 4", area: "Ballsbridge & Donnybrook" },
    "D05": { zone: "Dublin 5", area: "Raheny & Artane" },
    "D06": { zone: "Dublin 6", area: "Rathmines & Ranelagh" },
    "D06W": { zone: "Dublin 6W", area: "Templeogue" },
    "D07": { zone: "Dublin 7", area: "Phibsborough & Stoneybatter" },
    "D08": { zone: "Dublin 8", area: "Portobello & The Liberties" },
    "D09": { zone: "Dublin 9", area: "Drumcondra & Beaumont" },
    "D10": { zone: "Dublin 10", area: "Ballyfermot" },
    "D11": { zone: "Dublin 11", area: "Finglas" },
    "D12": { zone: "Dublin 12", area: "Crumlin & Kimmage" },
    "D13": { zone: "Dublin 13", area: "Howth & Sutton" },
    "D14": { zone: "Dublin 14", area: "Dundrum" },
    "D15": { zone: "Dublin 15", area: "Blanchardstown" },
    "D16": { zone: "Dublin 16", area: "Ballinteer" },
    "D17": { zone: "Dublin 17", area: "Coolock" },
    "D18": { zone: "Dublin 18", area: "Sandyford" },
    "D20": { zone: "Dublin 20", area: "Palmerstown" },
    "D22": { zone: "Dublin 22", area: "Clondalkin" },
    "D24": { zone: "Dublin 24", area: "Tallaght" },
    "A94": { zone: "Dún Laoghaire", area: "Blackrock" },
    "A96": { zone: "Dún Laoghaire", area: "Dún Laoghaire" },
    "A65": { zone: "South West", area: "Enniskerry / Stepaside" },
    "A98": { zone: "South Coast", area: "Bray & Greystones" },
    "K36": { zone: "North County", area: "Swords" },
    "K67": { zone: "North County", area: "Swords" },
    "K78": { zone: "West County", area: "Lucan" }
};

function normalisePostcode(input = "") {
    return input.trim().toUpperCase().replace(/[^A-Z0-9]/g, "");
}

function lookupPostcodeDetails(postcode = "") {
    const cleaned = normalisePostcode(postcode);
    if (!cleaned) return null;

    const keysToCheck = [];

    if (cleaned.startsWith("D06W")) {
        keysToCheck.push("D06W");
    }

    if (cleaned.length >= 3) {
        keysToCheck.push(cleaned.substring(0, 3));
    }

    if (cleaned.length >= 2) {
        keysToCheck.push(cleaned.substring(0, 2));
    }

    keysToCheck.push(cleaned);

    for (const key of keysToCheck) {
        if (dublinPostcodeLookup[key]) {
            return dublinPostcodeLookup[key];
        }
    }

    return null;
}

function formatIrishMobileInput(rawValue) {
    const digits = rawValue.replace(/\D/g, "");
    let normalised = digits;

    if (!normalised.startsWith("0896")) {
        normalised = `0896${normalised.replace(/^0896/, "")}`;
    }
    normalised = normalised.slice(0, 10); // 0896 + 6 digits

    const part1 = normalised.substring(0, 3);
    const part2 = normalised.substring(3, 4);
    const part3 = normalised.substring(4, 7);
    const part4 = normalised.substring(7, 10);

    return [
        part1,
        part2 ? part2 : "",
        part3 ? part3 : "",
        part4 ? part4 : ""
    ].filter(Boolean).join(" ");
}

function normaliseIrishPhoneForApi(input) {
    const digits = input.replace(/\D/g, "");
    if (!digits) return input.trim();

    if (digits.startsWith("353")) {
        return `+${digits}`;
    }

    if (digits.startsWith("0")) {
        return `+353${digits.substring(1)}`;
    }

    if (digits.startsWith("89")) {
        return `+353${digits}`;
    }

    return `+353${digits}`;
}

// Initialize when page loads
document.addEventListener('DOMContentLoaded', function() {
    console.log('🚀 SBS Dublin with DIRECT Cloudflare integration...');
    console.log('📸 Your real item:', dublinItems[0].name, 'ID:', dublinItems[0].cloudflareId);
    
    initializeCarousel();
    startAutoPlay();
    updateDebugInfo();
});

// Create carousel slides
function initializeCarousel() {
    const slidesContainer = document.getElementById('slides');
    const dotsContainer = document.getElementById('dots');
    
    slidesContainer.innerHTML = '';
    dotsContainer.innerHTML = '';
    
    dublinItems.forEach((item, index) => {
        // Create slide
        const slide = document.createElement('div');
        slide.className = 'slide';
        slide.style.backgroundImage = `url('${item.image}')`;
        slide.style.backgroundSize = 'cover';
        slide.style.backgroundPosition = 'center';
        slide.style.backgroundRepeat = 'no-repeat';
        
        // Test image loading for real Cloudflare items
        if (item.realItem && !item.fallback) {
            const img = new Image();
            img.onload = function() {
                console.log('✅ REAL CLOUDFLARE IMAGE LOADED:', item.name);
                updateDebugInfo();
            };
            img.onerror = function() {
                console.log('❌ REAL CLOUDFLARE IMAGE FAILED:', item.name);
                slide.style.backgroundImage = `url('data:image/svg+xml,%3Csvg xmlns="http://www.w3.org/2000/svg" width="800" height="500" viewBox="0 0 800 500"%3E%3Crect width="800" height="500" fill="%23ff4444"/%3E%3Ctext x="400" y="200" font-family="Arial" font-size="24" fill="%23ffffff" text-anchor="middle"%3ECloudflare Image Failed%3C/text%3E%3Ctext x="400" y="240" font-family="Arial" font-size="16" fill="%23ffffff" text-anchor="middle"%3E${item.name}%3C/text%3E%3Ctext x="400" y="280" font-family="Arial" font-size="14" fill="%23ffffff" text-anchor="middle"%3EID: ${item.cloudflareId}%3C/text%3E%3C/svg%3E')`;
                updateDebugInfo();
            };
            img.src = item.image;
        }
        
        slide.innerHTML = `
            <div class="slide-overlay"></div>
            <div class="slide-content">
                <span class="slide-tag sbs-tag-${item.tags[0].toLowerCase()}">${item.tags[0]}</span>
                <h3 class="slide-title">${item.name}</h3>
                <p class="slide-description">${item.description}</p>
                <span class="slide-price">€${item.price}</span>
                ${item.size ? `<span class="slide-size">Size: ${item.size}</span>` : ''}
                ${item.realItem ? '<span class="real-item-badge">📸 REAL CLOUDFLARE IMAGE</span>' : ''}
                <button class="cta-button" onclick="openModal('${item.name}')">
                    Get This Piece
                </button>
            </div>
        `;
        
        slidesContainer.appendChild(slide);
        
        // Create dot
        const dot = document.createElement('div');
        dot.className = `dot ${index === 0 ? 'active' : ''}`;
        dot.onclick = () => goToSlide(index);
        dotsContainer.appendChild(dot);
    });
    
    slides = document.querySelectorAll('.slide');
    console.log(`✅ Carousel initialized with ${slides.length} items (1 real Cloudflare image)`);
}

// Update debug information
function updateDebugInfo() {
    const realCount = dublinItems.filter(item => item.realItem).length;
    const fallbackCount = dublinItems.filter(item => item.fallback).length;
    
    document.getElementById('real-count').textContent = realCount;
    document.getElementById('fallback-count').textContent = fallbackCount;
    document.getElementById('total-items').textContent = dublinItems.length;
    
    // Test Cloudflare connectivity with your actual image
    const testImg = new Image();
    testImg.onload = function() {
        document.getElementById('cloudflare-status').textContent = 'Connected ✅';
        console.log('✅ Cloudflare connectivity confirmed');
    };
    testImg.onerror = function() {
        document.getElementById('cloudflare-status').textContent = 'Failed ❌';
        console.log('❌ Cloudflare connectivity failed');
    };
    testImg.src = dublinItems[0].image; // Test your real image
}

// Navigation functions
function goToSlide(index) {
    currentSlide = index;
    const slidesContainer = document.getElementById('slides');
    const dots = document.querySelectorAll('.dot');
    
    slidesContainer.style.transform = `translateX(-${currentSlide * 100}%)`;
    
    dots.forEach((dot, i) => {
        dot.className = i === currentSlide ? 'dot active' : 'dot';
    });
    
    const item = dublinItems[index];
    console.log(`📱 Viewing: ${item.name} ${item.realItem ? '(REAL CLOUDFLARE)' : '(FALLBACK)'}`);
}

function nextSlide() {
    currentSlide = (currentSlide + 1) % slides.length;
    goToSlide(currentSlide);
}

function prevSlide() {
    currentSlide = (currentSlide - 1 + slides.length) % slides.length;
    goToSlide(currentSlide);
}

function startAutoPlay() {
    slideInterval = setInterval(nextSlide, 7000); // 7 seconds
    console.log('▶️ Auto-play started');
}

function stopAutoPlay() {
    if (slideInterval) {
        clearInterval(slideInterval);
        slideInterval = null;
        console.log('⏹️ Auto-play stopped');
    }
}

// Modal functions
function openModal(itemName = '') {
    stopAutoPlay();
    const modal = document.getElementById('contact-modal');
    modal.style.display = 'block';
    
    const interestField = document.querySelector('input[name="interest"]');
    const itemField = document.getElementById('item-name');
    const form = document.getElementById('contact-form');

    if (interestField && itemName) {
        interestField.value = `Interested in: ${itemName}`;
    }
    if (itemField) {
        itemField.value = itemName || 'Dublin Streetwear Enquiry';
    }
    if (form) {
        form.dataset.itemName = itemName || '';
    }
    
    console.log(`📧 Contact modal opened for: ${itemName}`);
}

function closeModal() {
    const modal = document.getElementById('contact-modal');
    modal.style.display = 'none';
    
    document.getElementById('contact-form').reset();
    document.getElementById('success-msg').style.display = 'none';
    document.querySelector('#contact-form').style.display = 'block';
    
    startAutoPlay();
    console.log('❌ Contact modal closed');
}

// Form submission with real Dublin Lead API
async function submitLead(event) {
    event.preventDefault();
    
    const form = event.target;
    const submitBtn = form.querySelector('.submit-btn');
    const formData = new FormData(form);
    const postcodeInput = form.querySelector('input[name="postcode"]');
    const phoneInput = form.querySelector('input[name="phone"]');
    const addressField = form.querySelector('textarea[name="address"]');
    const postcodeHint = document.getElementById('postcode-hint');

    // Normalise phone number and postcode before sending
    const rawPhone = phoneInput ? phoneInput.value : '';
    const formattedPhone = normaliseIrishPhoneForApi(rawPhone);
    const postcodeCanonical = postcodeInput ? normalisePostcode(postcodeInput.value) : '';
    const postcodeDetails = lookupPostcodeDetails(postcodeCanonical);

    if (postcodeDetails && postcodeHint) {
        postcodeHint.textContent = `✅ ${postcodeDetails.zone} • ${postcodeDetails.area}`;
        postcodeHint.classList.add('valid');
        postcodeHint.classList.remove('alert');
    }
    
    submitBtn.disabled = true;
    submitBtn.textContent = '📧 Sending to Dublin API...';
    
    const leadData = {
        name: formData.get('name'),
        email: formData.get('email'),
        phone: formattedPhone,
        phoneDisplay: rawPhone,
        postcode: postcodeCanonical,
        address: formData.get('address'),
        item: formData.get('item') || form.dataset.itemName || formData.get('interest') || 'Dublin Streetwear Enquiry',
        interest: formData.get('interest') || 'Dublin streetwear inquiry',
        consent: formData.get('consent') === 'on',
        source: 'dublin-direct-cloudflare'
    };
    
    console.log('📧 Submitting to Dublin Lead API:', leadData);
    
    try {
        const response = await fetch('http://localhost:9600/api/leads', {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json',
            },
            body: JSON.stringify(leadData)
        });
        
        const result = await response.json();
        
        if (response.ok && result.success) {
            const followUpText = result.followUpDue || 'Within 24 hours';
            const detectedZone = result.dublinZone || (postcodeDetails ? postcodeDetails.zone : 'Detected automatically');
            const confirmedPostcode = result.postcode || leadData.postcode || 'Provided at collection';

            // Show success with Dublin-specific info
            form.style.display = 'none';
            const successMsg = document.getElementById('success-msg');
            successMsg.innerHTML = `
                <h3>✅ Dublin Lead Captured!</h3>
                <p><strong>Lead ID:</strong> ${result.leadId}</p>
                <p>Thanks ${leadData.name}! We'll contact you about this Dublin piece via WhatsApp or Instagram.</p>
                <p><strong>Dublin Zone:</strong> ${detectedZone}</p>
                <p><strong>Postcode:</strong> ${confirmedPostcode}</p>
                <p><strong>Follow-up:</strong> ${followUpText}</p>
                <p><small style="color: #00ff41;">Your Dublin streetwear awaits! 🏪</small></p>
            `;
            successMsg.style.display = 'block';
            
            console.log('✅ Dublin lead captured successfully:', result.leadId);
            console.log('📍 Dublin zone:', detectedZone);
            console.log('⏰ Follow-up due:', followUpText);
            if (result.lead) {
                console.log('🧾 Lead summary:', result.lead);
            }
            
            // Auto-close modal after 5 seconds for business efficiency
            setTimeout(closeModal, 5000);
        } else {
            // Show Dublin-specific validation errors
            const errors = result.errors || [result.error || result.detail || 'Submission failed'];
            alert(`❌ Dublin Validation Errors:\n\n${errors.join('\n')}\n\nPlease check:\n• Irish phone format (+353)\n• Dublin address required`);
            console.error('❌ Dublin lead validation failed:', errors);
            if (postcodeHint) {
                postcodeHint.classList.remove('valid');
                postcodeHint.classList.add('alert');
                postcodeHint.textContent = '⚠️ Please double-check your Dublin postcode / Eircode.';
            }
        }
    } catch (error) {
        alert('🔌 Dublin API connection error. Please check if the lead capture server is running on localhost:9600');
        console.error('❌ Dublin API connection failed:', error);
    } finally {
        // Re-enable button
        submitBtn.disabled = false;
        submitBtn.textContent = 'Send Interest';
    }
}

document.addEventListener('DOMContentLoaded', () => {
    const phoneInput = document.getElementById('phone');
    const postcodeInput = document.getElementById('postcode');
    const addressField = document.getElementById('address');
    const postcodeHint = document.getElementById('postcode-hint');

    if (phoneInput) {
        phoneInput.addEventListener('focus', () => {
            if (!phoneInput.value.trim()) {
                phoneInput.value = '089 6';
            }
        });

        phoneInput.addEventListener('input', () => {
            phoneInput.value = formatIrishMobileInput(phoneInput.value);
        });
    }

    if (postcodeInput) {
        postcodeInput.addEventListener('input', () => {
            let cleaned = normalisePostcode(postcodeInput.value);
            if (cleaned.length > 7) {
                cleaned = cleaned.substring(0, 7);
            }

            const display = cleaned.length > 3 ? `${cleaned.substring(0,3)} ${cleaned.substring(3)}`.trim() : cleaned;
            postcodeInput.value = display;

            const details = lookupPostcodeDetails(cleaned);

            if (details) {
                postcodeHint.textContent = `✅ ${details.zone} • ${details.area}`;
                postcodeHint.classList.add('valid');
                postcodeHint.classList.remove('alert');

                if (addressField && (addressField.dataset.autofill === 'true' || !addressField.value.trim())) {
                    addressField.value = `${details.area}, ${details.zone}, Dublin`; 
                    addressField.dataset.autofill = 'true';
                }
            } else {
                postcodeHint.textContent = 'Enter your Dublin district or Eircode – we’ll help fill your address.';
                postcodeHint.classList.remove('valid');
                postcodeHint.classList.remove('alert');

                if (addressField) {
                    addressField.dataset.autofill = addressField.value.trim() ? 'false' : 'true';
                }
            }
        });
    }

    if (addressField) {
        addressField.addEventListener('input', () => {
            if (addressField.value.trim()) {
                addressField.dataset.autofill = 'false';
            }
        });
    }
});

// Keyboard navigation
document.addEventListener('keydown', function(event) {
    if (document.getElementById('contact-modal').style.display === 'block') {
        if (event.key === 'Escape') {
            closeModal();
        }
        return;
    }
    
    switch(event.key) {
        case 'ArrowLeft':
            event.preventDefault();
            prevSlide();
            break;
        case 'ArrowRight':
            event.preventDefault();
            nextSlide();
            break;
        case ' ':
            event.preventDefault();
            openModal();
            break;
        case 't':
        case 'T':
            // Test Cloudflare image
            console.log('🔍 Testing Cloudflare image:', dublinItems[0].image);
            updateDebugInfo();
            break;
    }
});

// Close modal when clicking outside
window.onclick = function(event) {
    const modal = document.getElementById('contact-modal');
    if (event.target === modal) {
        closeModal();
    }
}

console.log('🏪 SBS Dublin with DIRECT Cloudflare integration loaded');
console.log('📸 Your real Cloudflare image ID: 965aa707-baf6-4118-146c-97053f344b00');
console.log('🔑 Press T to test Cloudflare, ← → to navigate, Space for contact');