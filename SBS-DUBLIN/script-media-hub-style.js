// SBS Dublin Streetwear JavaScript - Media Hub Style (Image Fix)

let currentSlide = 0;
let slides = [];
let slideInterval;

// Dublin streetwear items with Media Hub style image handling
const dublinItems = [
    {
        name: "Dublin Hoodie - Grafton Street Collection",
        description: "Limited edition hoodie celebrating Dublin's iconic shopping district",
        price: "89",
        category: "BN-CLOTHES",
        tags: ["FEATURED", "men", "hoodie", "black"],
        image: "data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='800' height='500' viewBox='0 0 800 500'%3E%3Crect width='800' height='500' fill='%23181824'/%3E%3Ctext x='400' y='220' font-family='Arial' font-size='24' fill='%23D4AF37' text-anchor='middle'%3EDublin Hoodie%3C/text%3E%3Ctext x='400' y='250' font-family='Arial' font-size='16' fill='%2300ff41' text-anchor='middle'%3EGrafton Street Collection%3C/text%3E%3Ctext x='400' y='280' font-family='Arial' font-size='20' fill='%23ffffff' text-anchor='middle'%3E€89%3C/text%3E%3C/svg%3E",
        fallback: true
    },
    {
        name: "Temple Bar Bomber Jacket",
        description: "Premium bomber inspired by Dublin's cultural quarter",
        price: "149", 
        category: "BN-CLOTHES",
        tags: ["NEW", "men", "jacket", "green"],
        image: "data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='800' height='500' viewBox='0 0 800 500'%3E%3Crect width='800' height='500' fill='%23232347'/%3E%3Ctext x='400' y='220' font-family='Arial' font-size='24' fill='%23D4AF37' text-anchor='middle'%3EBomber Jacket%3C/text%3E%3Ctext x='400' y='250' font-family='Arial' font-size='16' fill='%2300ff41' text-anchor='middle'%3ETemple Bar Collection%3C/text%3E%3Ctext x='400' y='280' font-family='Arial' font-size='20' fill='%23ffffff' text-anchor='middle'%3E€149%3C/text%3E%3C/svg%3E",
        fallback: true
    },
    {
        name: "Liffey River Joggers",
        description: "Comfortable streetwear paying homage to Dublin's lifeline",
        price: "79",
        category: "BN-CLOTHES",
        tags: ["TRENDING", "men", "tracksuit", "grey"],
        image: "data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='800' height='500' viewBox='0 0 800 500'%3E%3Crect width='800' height='500' fill='%23181824'/%3E%3Ctext x='400' y='220' font-family='Arial' font-size='24' fill='%23D4AF37' text-anchor='middle'%3ELiffey Joggers%3C/text%3E%3Ctext x='400' y='250' font-family='Arial' font-size='16' fill='%2300ff41' text-anchor='middle'%3EComfortable Streetwear%3C/text%3E%3Ctext x='400' y='280' font-family='Arial' font-size='20' fill='%23ffffff' text-anchor='middle'%3E€79%3C/text%3E%3C/svg%3E",
        fallback: true
    },
    {
        name: "Phoenix Park Tracksuit",
        description: "Urban-inspired tracksuit set for Dublin's outdoor lifestyle",
        price: "129",
        category: "BN-CLOTHES", 
        tags: ["STAFF-PICKS", "men", "tracksuit", "navy"],
        image: "data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='800' height='500' viewBox='0 0 800 500'%3E%3Crect width='800' height='500' fill='%23232347'/%3E%3Ctext x='400' y='220' font-family='Arial' font-size='24' fill='%23D4AF37' text-anchor='middle'%3ETracksuit Set%3C/text%3E%3Ctext x='400' y='250' font-family='Arial' font-size='16' fill='%2300ff41' text-anchor='middle'%3EPhoenix Park Collection%3C/text%3E%3Ctext x='400' y='280' font-family='Arial' font-size='20' fill='%23ffffff' text-anchor='middle'%3E€129%3C/text%3E%3C/svg%3E",
        fallback: true
    }
];

// Initialize when page loads (Media Hub style)
document.addEventListener('DOMContentLoaded', function() {
    console.log('🚀 SBS Dublin Showcase initializing (Media Hub style)...');
    initializeCarousel();
    startAutoPlay();
    testAPIConnection();
    
    // Add Media Hub style image loading
    setupImageHandling();
});

// Media Hub style image handling
function setupImageHandling() {
    console.log('🖼️ Setting up Media Hub style image handling...');
    
    // Preload all images with fallbacks
    dublinItems.forEach((item, index) => {
        if (!item.fallback) {
            const img = new Image();
            img.onload = function() {
                console.log(`✅ Image loaded: ${item.name}`);
            };
            img.onerror = function() {
                console.log(`⚠️ Image failed, using SVG placeholder: ${item.name}`);
                // Replace with SVG placeholder
                dublinItems[index].image = generateSVGPlaceholder(item);
                // Refresh carousel if needed
                if (slides.length > 0) {
                    updateSlideImage(index);
                }
            };
            img.src = item.image;
        }
    });
}

// Generate SVG placeholder (Media Hub style)
function generateSVGPlaceholder(item) {
    const colors = {
        'FEATURED': '%23D4AF37',
        'NEW': '%2300ff41', 
        'TRENDING': '%23a78bfa',
        'STAFF-PICKS': '%23f59e0b',
        'SALE': '%23f87171'
    };
    
    const tagColor = colors[item.tags[0]] || '%23D4AF37';
    const bgColor = '%23181824';
    
    return `data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='800' height='500' viewBox='0 0 800 500'%3E%3Crect width='800' height='500' fill='${bgColor}'/%3E%3Ctext x='400' y='200' font-family='Arial' font-size='24' fill='${tagColor}' text-anchor='middle'%3E${item.name}%3C/text%3E%3Ctext x='400' y='240' font-family='Arial' font-size='16' fill='%2300ff41' text-anchor='middle'%3E${item.description}%3C/text%3E%3Ctext x='400' y='280' font-family='Arial' font-size='28' fill='%23ffffff' text-anchor='middle'%3E€${item.price}%3C/text%3E%3Ctext x='400' y='320' font-family='Arial' font-size='14' fill='${tagColor}' text-anchor='middle'%3E${item.tags[0]}%3C/text%3E%3C/svg%3E`;
}

// Update slide image after load failure
function updateSlideImage(index) {
    const slide = slides[index];
    if (slide) {
        slide.style.backgroundImage = `url('${dublinItems[index].image}')`;
    }
}

// Create carousel slides (Media Hub enhanced)
function initializeCarousel() {
    const slidesContainer = document.getElementById('slides');
    const dotsContainer = document.getElementById('dots');
    
    slidesContainer.innerHTML = '';
    dotsContainer.innerHTML = '';
    
    dublinItems.forEach((item, index) => {
        // Create slide with Media Hub style error handling
        const slide = document.createElement('div');
        slide.className = 'slide';
        slide.style.backgroundImage = `url('${item.image}')`;
        slide.style.backgroundSize = 'cover';
        slide.style.backgroundPosition = 'center';
        slide.style.backgroundRepeat = 'no-repeat';
        
        slide.innerHTML = `
            <div class="slide-overlay"></div>
            <div class="slide-content">
                <span class="slide-tag sbs-tag-${item.tags[0].toLowerCase()}">${item.tags[0]}</span>
                <h3 class="slide-title">${item.name}</h3>
                <p class="slide-description">${item.description}</p>
                <span class="slide-price">€${item.price}</span>
                <button class="cta-button" onclick="openModal('${item.name}')">
                    Get This Piece
                </button>
            </div>
        `;
        
        slidesContainer.appendChild(slide);
        
        // Create dot with Media Hub style
        const dot = document.createElement('div');
        dot.className = `dot ${index === 0 ? 'active' : ''}`;
        dot.onclick = () => goToSlide(index);
        dotsContainer.appendChild(dot);
    });
    
    slides = document.querySelectorAll('.slide');
    console.log(`✅ Carousel initialized with ${slides.length} Dublin items (Media Hub style)`);
}

// Carousel navigation (unchanged but with logging)
function goToSlide(index) {
    currentSlide = index;
    const slidesContainer = document.getElementById('slides');
    const dots = document.querySelectorAll('.dot');
    
    slidesContainer.style.transform = `translateX(-${currentSlide * 100}%)`;
    
    dots.forEach((dot, i) => {
        dot.className = i === currentSlide ? 'dot active' : 'dot';
    });
    
    console.log(`📱 Switched to slide ${index + 1}: ${dublinItems[index].name}`);
}

function nextSlide() {
    currentSlide = (currentSlide + 1) % slides.length;
    goToSlide(currentSlide);
}

function prevSlide() {
    currentSlide = (currentSlide - 1 + slides.length) % slides.length;
    goToSlide(currentSlide);
}

// Auto-play functionality
function startAutoPlay() {
    slideInterval = setInterval(nextSlide, 5000); // 5 seconds
    console.log('▶️ Auto-play started (5s intervals)');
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
    
    // Set the interest field
    const interestField = document.querySelector('input[name="interest"]');
    if (interestField && itemName) {
        interestField.value = `Interested in: ${itemName}`;
    }
    
    console.log(`📧 Contact modal opened for: ${itemName}`);
}

function closeModal() {
    const modal = document.getElementById('contact-modal');
    modal.style.display = 'none';
    
    // Reset form
    document.getElementById('contact-form').reset();
    document.getElementById('success-msg').style.display = 'none';
    document.querySelector('#contact-form').style.display = 'block';
    
    startAutoPlay();
    console.log('❌ Contact modal closed');
}

// Form submission (Media Hub style error handling)
async function submitLead(event) {
    event.preventDefault();
    
    const form = event.target;
    const submitBtn = form.querySelector('.submit-btn');
    const formData = new FormData(form);
    
    // Disable button with Media Hub style feedback
    submitBtn.disabled = true;
    submitBtn.textContent = '📡 Sending...';
    
    // Prepare data
    const leadData = {
        name: formData.get('name'),
        email: formData.get('email'),
        phone: formData.get('phone'),
        address: formData.get('address'),
        interest: formData.get('interest') || 'General Dublin streetwear inquiry',
        consent: formData.get('consent') === 'on',
        source: 'dublin-showcase-media-hub-style'
    };
    
    console.log('📧 Submitting lead:', leadData);
    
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
            // Show success message (Media Hub style)
            form.style.display = 'none';
            document.getElementById('success-msg').style.display = 'block';
            
            console.log('✅ Lead submitted successfully:', result.leadId);
            
            // Auto-close modal after 3 seconds
            setTimeout(closeModal, 3000);
        } else {
            alert(`❌ Error: ${result.error || 'Failed to submit. Please try again.'}`);
            console.error('❌ Lead submission failed:', result.error);
        }
    } catch (error) {
        alert('🔌 Connection error. Please check if the SBS API is running on localhost:9600');
        console.error('❌ Network error:', error);
    } finally {
        // Re-enable button
        submitBtn.disabled = false;
        submitBtn.textContent = 'Send Interest';
    }
}

// Test API connection (Media Hub style)
async function testAPIConnection() {
    try {
        const response = await fetch('http://localhost:9600/api/health');
        if (response.ok) {
            const data = await response.json();
            console.log('✅ SBS API connected (Media Hub style):', data.version || 'v1.0');
        } else {
            console.warn('⚠️ SBS API not responding (check localhost:9600)');
        }
    } catch (error) {
        console.warn('⚠️ SBS API connection failed:', error.message);
        console.log('💡 Make sure the launcher started both servers');
    }
}

// Keyboard navigation (Media Hub enhanced)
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
        case 'h':
            // Media Hub style help
            console.log('🔑 Keyboard shortcuts: ← → (navigate), Space (contact), Esc (close), H (help)');
            break;
    }
});

// Close modal when clicking outside (Media Hub style)
window.onclick = function(event) {
    const modal = document.getElementById('contact-modal');
    if (event.target === modal) {
        closeModal();
    }
}

// Media Hub style logging
console.log('🏪 SBS Dublin Streetwear loaded (Media Hub style)');
console.log('🔑 Keyboard shortcuts: ← → (navigate), Space (contact), Esc (close), H (help)');