// SBS Dublin Streetwear JavaScript – Quick contact experience aligned with the master plan

let currentSlide = 0;
let slides = [];
let slideInterval = null;

const POSTCODE_HINTS = {
    D01: 'Dublin 1 • North Inner City',
    D02: 'Dublin 2 • City Centre South',
    D03: 'Dublin 3 • Clontarf & Fairview',
    D04: 'Dublin 4 • Ballsbridge & Sandymount',
    D06: 'Dublin 6 • Ranelagh & Rathmines',
    D06W: 'Dublin 6W • Kimmage & Templeogue',
    D07: 'Dublin 7 • Smithfield & Stoneybatter',
    D08: 'Dublin 8 • Liberties & Kilmainham',
    D09: 'Dublin 9 • Drumcondra & Whitehall',
    D10: 'Dublin 10 • Ballyfermot',
    D11: 'Dublin 11 • Glasnevin & Finglas',
    D12: 'Dublin 12 • Crumlin & Walkinstown',
    D13: 'Dublin 13 • Sutton & Baldoyle',
    D14: 'Dublin 14 • Dundrum & Churchtown',
    D15: 'Dublin 15 • Blanchardstown',
    D16: 'Dublin 16 • Ballinteer & Knocklyon',
    D17: 'Dublin 17 • Coolock & Darndale',
    D18: 'Dublin 18 • Sandyford & Stepaside',
    D20: 'Dublin 20 • Palmerstown',
    D22: 'Dublin 22 • Clondalkin',
    D24: 'Dublin 24 • Tallaght',
    A94: 'A94 • Blackrock & Stillorgan',
    K36: 'K36 • Swords',
    K78: 'K78 • Lucan'
};

const VALID_MOBILE_PREFIXES = ['83', '85', '86', '87', '88', '89'];

let postcodeLookupTimer = null;
let postcodeLookupController = null;

const dublinItems = [
    {
        name: 'Temple Bar Bomber Jacket',
        description: 'Premium bomber inspired by Dublin’s cultural quarter with satin lining and SBS badge detailing.',
        price: '149',
        category: 'BN-CLOTHES',
        tags: ['LIVE', 'new'],
        image: 'https://images.unsplash.com/photo-1551537482-f2075a1d41f2?w=800&h=500&fit=crop'
    },
    {
        name: 'Grafton Street Hoodie',
        description: 'Limited run hoodie celebrating Dublin’s shopping district. Heavyweight fleece, built for the Irish chill.',
        price: '89',
        category: 'BN-CLOTHES',
        tags: ['FEATURED', 'drop'],
        image: 'https://images.unsplash.com/photo-1556821840-3a63f95609a7?w=800&h=500&fit=crop'
    },
    {
        name: 'Liffey River Joggers',
        description: 'Tapered joggers with reflective piping, inspired by late-night runs along the Liffey.',
        price: '79',
        category: 'BN-CLOTHES',
        tags: ['TRENDING', 'men'],
        image: 'https://images.unsplash.com/photo-1506629905607-d405d7b61d84?w=800&h=500&fit=crop'
    }
];

document.addEventListener('DOMContentLoaded', () => {
    console.log('🚀 SBS Dublin quick contact experience launching...');
    initializeCarousel();
    startAutoPlay();
    setupQuickCard();
    testAPIConnection();

    const carousel = document.getElementById('carousel');
    if (carousel) {
        carousel.addEventListener('mouseenter', stopAutoPlay);
        carousel.addEventListener('mouseleave', startAutoPlay);
    }
});

function initializeCarousel() {
    const slidesContainer = document.getElementById('slides');
    const dotsContainer = document.getElementById('dots');

    if (!slidesContainer || !dotsContainer) {
        console.warn('⚠️ Carousel containers not found.');
        return;
    }

    slidesContainer.innerHTML = '';
    dotsContainer.innerHTML = '';

    dublinItems.forEach((item, index) => {
        const slide = document.createElement('div');
        slide.className = 'slide';
        slide.style.backgroundImage = `url('${item.image}')`;

        slide.innerHTML = `
            <div class="slide-overlay"></div>
            <div class="slide-content">
                <span class="slide-tag">${item.tags[0]}</span>
                <h3 class="slide-title">${item.name}</h3>
                <p class="slide-description">${item.description}</p>
                <span class="slide-price">€${item.price}</span>
                <button class="cta-button" type="button" data-item="${item.name}">
                    Hold this drop
                </button>
            </div>
        `;

        const ctaButton = slide.querySelector('.cta-button');
        ctaButton.addEventListener('click', () => focusQuickCard(item.name));

        slidesContainer.appendChild(slide);

        const dot = document.createElement('div');
        dot.className = `dot ${index === 0 ? 'active' : ''}`;
        dot.addEventListener('click', () => goToSlide(index));
        dotsContainer.appendChild(dot);
    });

    slides = document.querySelectorAll('.slide');

    updateImageStatus(`Loaded ${slides.length} SBS drops`);
    console.log(`✅ Carousel ready with ${slides.length} featured pieces.`);
}

function updateImageStatus(message) {
    const statusElement = document.getElementById('image-status');
    if (statusElement) {
        statusElement.textContent = message;
    }
}

function goToSlide(index) {
    if (!slides.length) {
        return;
    }

    currentSlide = index;
    const slidesContainer = document.getElementById('slides');
    const dots = document.querySelectorAll('.dot');

    if (slidesContainer) {
        slidesContainer.style.transform = `translateX(-${currentSlide * 100}%)`;
    }

    dots.forEach((dot, i) => {
        dot.classList.toggle('active', i === currentSlide);
    });
}

function nextSlide() {
    if (!slides.length) {
        return;
    }
    currentSlide = (currentSlide + 1) % slides.length;
    goToSlide(currentSlide);
}

function prevSlide() {
    if (!slides.length) {
        return;
    }
    currentSlide = (currentSlide - 1 + slides.length) % slides.length;
    goToSlide(currentSlide);
}

function startAutoPlay() {
    if (slideInterval || slides.length <= 1) {
        return;
    }
    slideInterval = setInterval(nextSlide, 5500);
}

function stopAutoPlay() {
    if (slideInterval) {
        clearInterval(slideInterval);
        slideInterval = null;
    }
}

function setupQuickCard() {
    const form = document.getElementById('lead-form');
    const phoneInput = document.getElementById('phone');
    const instagramInput = document.getElementById('instagram');
    const postcodeInput = document.getElementById('postcode');
    const addressInput = document.getElementById('address');
    const quickCard = document.getElementById('lead-card');

    if (form) {
        form.addEventListener('submit', submitLead);
    }

    if (phoneInput) {
        phoneInput.addEventListener('input', () => {
            const sanitised = sanitisePhoneInput(phoneInput.value);
            if (sanitised !== phoneInput.value) {
                const currentPos = typeof phoneInput.selectionStart === 'number' ? phoneInput.selectionStart : sanitised.length;
                const diff = phoneInput.value.length - sanitised.length;
                const nextPos = Math.max(currentPos - diff, 0);
                phoneInput.value = sanitised;
                requestAnimationFrame(() => {
                    phoneInput.setSelectionRange(nextPos, nextPos);
                });
            }
        });
        phoneInput.addEventListener('blur', () => {
            const formatted = formatIrishPhone(phoneInput.value);
            phoneInput.value = formatted;
        });
    }

    if (instagramInput) {
        instagramInput.addEventListener('blur', () => {
            const value = instagramInput.value.trim();
            if (value && !value.startsWith('@')) {
                instagramInput.value = `@${value.replace(/^@+/, '')}`;
            }
        });
    }

    if (postcodeInput) {
        postcodeInput.addEventListener('input', () => handlePostcodeChange(postcodeInput.value));
        postcodeInput.addEventListener('blur', () => handlePostcodeChange(postcodeInput.value, { forceLookup: true }));
    }

    if (addressInput) {
        addressInput.addEventListener('input', () => {
            addressInput.dataset.autofilled = 'manual';
        });
    }

    if (quickCard) {
        quickCard.addEventListener('mouseenter', stopAutoPlay);
        quickCard.addEventListener('mouseleave', startAutoPlay);
    }
}

function sanitisePhoneInput(value) {
    return value.replace(/[^0-9+\s]/g, '');
}

function stripToDigits(value) {
    return value.replace(/\D/g, '');
}

function toNationalMobile(digits) {
    let cleaned = digits;

    if (cleaned.startsWith('00')) {
        cleaned = cleaned.slice(2);
    }

    if (cleaned.startsWith('353')) {
        cleaned = cleaned.slice(3);
    }

    if (!cleaned.startsWith('0')) {
        cleaned = `0${cleaned}`;
    }

    return cleaned;
}

function formatIrishPhone(raw) {
    const digits = stripToDigits(raw);
    if (!digits) {
        return '';
    }

    let national = toNationalMobile(digits);
    if (national.length > 10) {
        national = national.slice(0, 10);
    }

    if (national.length <= 3) {
        return national;
    }

    const parts = [national.slice(0, 3)];
    if (national.length > 3) {
        parts.push(national.slice(3, 6));
    }
    if (national.length > 6) {
        parts.push(national.slice(6));
    }

    return parts.filter(Boolean).join(' ').trim();
}

function normaliseIrishPhone(raw) {
    const digits = stripToDigits(raw);
    if (!digits) {
        return '';
    }

    const national = toNationalMobile(digits);
    if (national.length !== 10) {
        return '';
    }

    if (!national.startsWith('08')) {
        return '';
    }

    const prefix = national.slice(1, 3);
    if (!VALID_MOBILE_PREFIXES.includes(prefix)) {
        return '';
    }

    const mid = national.slice(3, 6);
    const last = national.slice(6);

    return `+353 ${prefix} ${mid} ${last}`;
}

function setPostcodeHint(message, state = '') {
    const hint = document.getElementById('postcode-hint');
    if (!hint) {
        return;
    }

    hint.textContent = message;
    hint.classList.remove('valid', 'alert', 'loading');
    if (state) {
        hint.classList.add(state);
    }
}

function handlePostcodeChange(rawValue, options = {}) {
    const value = (rawValue || '').trim();

    if (!value) {
        if (postcodeLookupController) {
            postcodeLookupController.abort();
            postcodeLookupController = null;
        }
        setPostcodeHint('Helps us match you to the right delivery zone.');
        return;
    }

    const upper = value.toUpperCase();
    const match = Object.keys(POSTCODE_HINTS).find(code => upper.startsWith(code));

    if (match) {
        setPostcodeHint(POSTCODE_HINTS[match], 'valid');
    } else {
        setPostcodeHint('We’ll try to map it automatically. If we can’t, we’ll confirm manually.');
    }

    const minimumLookupLength = upper.startsWith('D') ? 3 : 5;

    if (upper.length >= minimumLookupLength || options.forceLookup) {
        schedulePostcodeLookup(upper);
    }
}

function schedulePostcodeLookup(code) {
    if (postcodeLookupTimer) {
        clearTimeout(postcodeLookupTimer);
    }

    postcodeLookupTimer = setTimeout(() => {
        lookupAddressByPostcode(code).catch(() => {
            // Already handled inside lookup; no-op here.
        });
    }, 350);
}

async function lookupAddressByPostcode(code) {
    const trimmed = (code || '').replace(/\s+/g, '').toUpperCase();
    if (!trimmed || trimmed.length < 3) {
        return;
    }

    if (postcodeLookupController) {
        postcodeLookupController.abort();
    }

    postcodeLookupController = new AbortController();

    setPostcodeHint(`Searching ${code.toUpperCase()}…`, 'loading');

    try {
        const response = await fetch(`http://localhost:9800/api/eircode?code=${encodeURIComponent(trimmed)}`, {
            signal: postcodeLookupController.signal
        });

        if (!response.ok) {
            if (response.status === 404) {
                setPostcodeHint('We couldn’t find that Eircode. Double-check the characters.', 'alert');
            } else {
                setPostcodeHint('Eircode lookup is unavailable right now. We’ll route it manually.', 'alert');
            }
            return;
        }

        const data = await response.json();
        const addressInput = document.getElementById('address');
        const postcodeInput = document.getElementById('postcode');
        const addressLines = Array.isArray(data.addressLines) ? data.addressLines.filter(Boolean) : [];

        if (postcodeInput && data.canonical) {
            postcodeInput.value = data.canonical;
        }

        if (addressInput && addressLines.length) {
            const userHasManualValue = addressInput.dataset.autofilled === 'manual' && addressInput.value.trim().length > 5;
            if (!userHasManualValue) {
                addressInput.value = addressLines.join(', ');
                addressInput.dataset.autofilled = 'lookup';
            }
        }

        if (data.summary) {
            setPostcodeHint(`Found • ${data.summary}`, 'valid');
        } else if (data.zone) {
            setPostcodeHint(`Found zone • ${data.zone}`, 'valid');
        } else {
            setPostcodeHint('Eircode recognised. We’ll confirm the exact address shortly.', 'valid');
        }
    } catch (error) {
        if (error.name === 'AbortError') {
            return;
        }
        console.warn('⚠️ Eircode lookup failed:', error);
        setPostcodeHint('Couldn’t reach the Eircode service. Try again in a moment.', 'alert');
    } finally {
        postcodeLookupController = null;
    }
}

function displayFormErrors(errors) {
    const errorBox = document.getElementById('form-errors');
    if (!errorBox) {
        return;
    }
    if (!errors.length) {
        errorBox.hidden = true;
        errorBox.textContent = '';
        return;
    }

    errorBox.innerHTML = errors.map(err => `<span>• ${err}</span>`).join('');
    errorBox.hidden = false;
}

function clearFormErrors() {
    displayFormErrors([]);
}

function focusQuickCard(itemName) {
    const card = document.getElementById('lead-card');
    const selectedItem = document.getElementById('selected-item');
    const hiddenInput = document.getElementById('selected-item-input');
    const notes = document.getElementById('notes');
    const nameInput = document.getElementById('first-name');

    if (itemName && selectedItem && hiddenInput) {
        selectedItem.textContent = `Holding: ${itemName}`;
        selectedItem.hidden = false;
        hiddenInput.value = itemName;

        if (notes && !notes.value) {
            notes.value = `Interested in ${itemName}`;
        }
    }

    if (card) {
        card.scrollIntoView({ behavior: 'smooth', block: 'center' });
    }

    setTimeout(() => {
        if (nameInput) {
            nameInput.focus({ preventScroll: true });
        }
    }, 250);

    stopAutoPlay();
}

function resetQuickCard() {
    const form = document.getElementById('lead-form');
    const successPanel = document.getElementById('lead-success');
    const selectedItem = document.getElementById('selected-item');
    const hiddenInput = document.getElementById('selected-item-input');
    const phoneInput = document.getElementById('phone');
    const postcodeInput = document.getElementById('postcode');
    const addressInput = document.getElementById('address');
    const notes = document.getElementById('notes');

    if (form) {
        form.reset();
        form.hidden = false;
    }
    if (successPanel) {
        successPanel.hidden = true;
    }
    if (selectedItem) {
        selectedItem.hidden = true;
        selectedItem.textContent = '';
    }
    if (hiddenInput) {
        hiddenInput.value = '';
    }
    if (phoneInput) {
        phoneInput.value = '';
    }
    if (postcodeInput) {
        postcodeInput.value = '';
    }
    if (addressInput) {
        addressInput.value = '';
        addressInput.dataset.autofilled = 'false';
    }
    if (notes) {
        notes.value = '';
    }

    clearFormErrors();
    setPostcodeHint('Helps us match you to the right delivery zone.');
    startAutoPlay();
}

async function submitLead(event) {
    event.preventDefault();

    const form = event.target;
    const submitBtn = form.querySelector('.submit-btn');
    const successPanel = document.getElementById('lead-success');
    const successMessage = document.getElementById('success-message');
    const successDetail = document.getElementById('success-detail');

    clearFormErrors();

    const formData = new FormData(form);
    const name = (formData.get('name') || '').trim();
    const phoneRaw = (formData.get('phone') || '').trim();
    const phoneDisplay = formatIrishPhone(phoneRaw);
    const phoneNormalised = normaliseIrishPhone(phoneRaw);
    const instagram = (formData.get('instagram') || '').trim();
    const address = (formData.get('address') || '').trim();
    const postcode = ((formData.get('postcode') || '')).trim().toUpperCase();
    const notes = (formData.get('interest') || '').trim();
    const selectedItem = (formData.get('selectedItem') || '').trim();
    const consent = formData.get('consent') === 'on';

    const errors = [];

    if (!name) {
        errors.push('Name is required.');
    }
    if (!phoneNormalised && !instagram) {
        errors.push('Add an Irish phone or your IG/Snap handle.');
    }
    if (phoneRaw && !phoneNormalised) {
        errors.push('Use an Irish 08 number so we can WhatsApp you.');
    }
    if (!address && !postcode) {
        errors.push('Drop your Dublin area or postcode so we can route delivery.');
    }
    if (!consent) {
        errors.push('Consent is required before we reach out.');
    }

    if (errors.length) {
        displayFormErrors(errors);
        return;
    }

    const preferredContact = phoneNormalised ? 'phone' : 'instagram';
    const interest = notes || (selectedItem ? `Interested in ${selectedItem}` : 'General Dublin streetwear inquiry');

    const payload = {
        name,
        phone: phoneNormalised || null,
        phoneDisplay: phoneDisplay || null,
        instagram: instagram || null,
        address,
        postcode,
        interest,
        selectedItem,
        consent,
        preferredContact,
        source: 'dublin-showcase',
        email: null
    };

    submitBtn.disabled = true;
    submitBtn.textContent = 'Sending to the SBS crew…';

    try {
        stopAutoPlay();

        const response = await fetch('http://localhost:9800/api/leads', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify(payload)
        });

        const result = await response.json();

        if (!response.ok || !result.success) {
            const validationErrors = result.errors || [result.error || 'Submission failed.'];
            displayFormErrors(validationErrors);
            console.warn('❌ Lead validation failed:', validationErrors);
            return;
        }

        console.log('✅ Dublin lead captured:', result.leadId, result.lead);

        form.hidden = true;
        if (successPanel && successMessage && successDetail) {
            successMessage.textContent = `Thanks ${name}, we’re keeping this drop aside for you.`;

            const zone = result.lead?.dublinZone || resolvePostcodeHint(postcode) || 'We’ll confirm the zone shortly.';
            const contactLine = preferredContact === 'phone' && phoneDisplay
                ? `We’ll reach you on ${phoneDisplay}.`
                : instagram ? `Expect a DM at ${instagram}.` : 'We’ll reach out shortly.';

            successDetail.textContent = `${contactLine} Delivery zone: ${zone}.`;
            successPanel.hidden = false;
        }
    } catch (error) {
        console.error('❌ Dublin API connection failed:', error);
        displayFormErrors(['Couldn’t reach the Dublin API. Make sure the server on port 9600 is running.']);
    } finally {
        submitBtn.disabled = false;
        submitBtn.textContent = 'Send in under 30 seconds';
    }
}

function resolvePostcodeHint(code) {
    if (!code) {
        return '';
    }
    const upper = code.toUpperCase();
    const key = Object.keys(POSTCODE_HINTS).find(item => upper.startsWith(item));
    return key ? POSTCODE_HINTS[key] : '';
}

async function testAPIConnection() {
    try {
        const response = await fetch('http://localhost:9800/api/health');
        if (response.ok) {
            const data = await response.json();
            console.log('✅ SBS API connected:', data.version);
        } else {
            console.warn('⚠️ SBS API not responding');
        }
    } catch (error) {
        console.warn('⚠️ SBS API connection failed:', error.message);
    }
}

function formHasFocus() {
    const active = document.activeElement;
    const card = document.getElementById('lead-card');
    return active && card && card.contains(active);
}

document.addEventListener('keydown', (event) => {
    if (formHasFocus()) {
        return;
    }

    if (event.key === 'ArrowLeft') {
        prevSlide();
    } else if (event.key === 'ArrowRight') {
        nextSlide();
    } else if (event.key === ' ') {
        event.preventDefault();
        focusQuickCard();
    }
});

window.focusQuickCard = focusQuickCard;
window.resetQuickCard = resetQuickCard;