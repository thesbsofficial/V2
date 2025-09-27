// SBS Dublin Streetwear JavaScript - Real Cloudflare Images

let currentSlide = 0;
let slides = [];
let slideInterval;
let dublinItems = []; // Will be loaded from your Cloudflare inventory

// Cloudflare configuration
const CLOUDFLARE_CONFIG = {
    accountHash: '7B8CAeDtA5h1f1Dyh_X-hg', // From your technical specs
    accountId: '625959b904a63f24f6bb7ec9b8c1ed7c',
    deliveryUrl: 'https://imagedelivery.net'
};

// Initialize when page loads
document.addEventListener('DOMContentLoaded', function() {
    console.log('🚀 SBS Dublin Showcase initializing with real Cloudflare images...');
    loadRealInventory();
});

// Load real inventory from your items.json and Cloudflare
async function loadRealInventory() {
    try {
        console.log('📦 Loading real SBS inventory...');
        
        // Load your items from the local JSON file
        const response = await fetch('/data/items.json');
        if (!response.ok) {
            throw new Error('Could not load items.json');
        }
        
        const itemsData = await response.json();
        const items = itemsData.value || itemsData;
        
        if (!items || items.length === 0) {
            throw new Error('No items found in inventory');
        }
        
        console.log(`✅ Found ${items.length} items in inventory`);
        
        // Convert your inventory items to Dublin showcase format
        dublinItems = items
            .filter(item => item.status === 'available' && !item.tags.includes('DELETED'))
            .map(item => convertToDublinItem(item))
            .slice(0, 6); // Show max 6 items in carousel
        
        if (dublinItems.length === 0) {
            console.warn('⚠️ No available items found, using fallback items');
            loadFallbackItems();
        } else {
            console.log(`✅ Converted ${dublinItems.length} items for Dublin showcase`);
            initializeCarousel();
            startAutoPlay();
        }
        
    } catch (error) {
        console.error('❌ Failed to load real inventory:', error);
        console.log('🔄 Loading fallback items...');
        loadFallbackItems();
    }
    
    testAPIConnection();
}

// Convert your SBS inventory item to Dublin showcase format
function convertToDublinItem(item) {
    // Generate Cloudflare image URL
    const imageUrl = `${CLOUDFLARE_CONFIG.deliveryUrl}/${CLOUDFLARE_CONFIG.accountHash}/${item.cloudflareId}/w=800,h=500`;
    
    // Extract info from filename
    const category = item.category || 'STREETWEAR';
    const size = item.size || '';
    
    // Generate Dublin-friendly name and description
    const dublinName = generateDublinName(item, category);
    const dublinDescription = generateDublinDescription(item, category);
    const price = generatePrice(category);
    
    return {
        name: dublinName,
        description: dublinDescription,
        price: price,
        category: category,
        tags: item.tags.filter(tag => tag !== 'DELETED'),
        image: imageUrl,
        cloudflareId: item.cloudflareId,
        originalItem: item,
        size: size,
        fallback: false
    };
}

// Generate Dublin-themed names
function generateDublinName(item, category) {
    const dublinAreas = ['Grafton Street', 'Temple Bar', 'Phoenix Park', 'Trinity', 'Liffey River', 'Dublin Bay'];
    const randomArea = dublinAreas[Math.floor(Math.random() * dublinAreas.length)];
    
    if (category === 'BN-SHOES') {
        return `${randomArea} Sneakers - Limited Edition`;
    } else if (category === 'BN-CLOTHES') {
        const clothingTypes = ['Hoodie', 'Jacket', 'Tracksuit', 'Tee'];
        const randomType = clothingTypes[Math.floor(Math.random() * clothingTypes.length)];
        return `${randomArea} ${randomType} - Dublin Collection`;
    } else {
        return `${randomArea} Streetwear - SBS Exclusive`;
    }
}

// Generate Dublin-themed descriptions
function generateDublinDescription(item, category) {
    const descriptions = [
        "Premium streetwear celebrating Dublin's urban culture",
        "Limited edition piece from Dublin's finest collection",
        "Exclusive drop for Dublin's streetwear enthusiasts",
        "Urban style inspired by Dublin's iconic landmarks",
        "Street-ready fashion for Dublin's modern youth"
    ];
    
    const baseDesc = descriptions[Math.floor(Math.random() * descriptions.length)];
    const sizeInfo = item.size ? ` • Size: ${item.size.replace('-', ' ')}` : '';
    
    return baseDesc + sizeInfo;
}

// Generate realistic Dublin prices
function generatePrice(category) {
    if (category === 'BN-SHOES') {
        return Math.floor(Math.random() * 100) + 80; // €80-180
    } else if (category === 'BN-CLOTHES') {
        return Math.floor(Math.random() * 80) + 60; // €60-140
    } else {
        return Math.floor(Math.random() * 60) + 40; // €40-100
    }
}

// Fallback items (if real inventory fails to load)
function loadFallbackItems() {
    dublinItems = [
        {
            name: "Dublin Hoodie - Grafton Street Collection",
            description: "Limited edition hoodie celebrating Dublin's iconic shopping district",
            price: "89",
            category: "BN-CLOTHES",
            tags: ["FEATURED", "men", "hoodie", "black"],
            image: generateSVGPlaceholder("Dublin Hoodie", "89", "FEATURED"),
            fallback: true
        },
        {
            name: "Temple Bar Bomber Jacket",
            description: "Premium bomber inspired by Dublin's cultural quarter",
            price: "149", 
            category: "BN-CLOTHES",
            tags: ["NEW", "men", "jacket", "green"],
            image: generateSVGPlaceholder("Bomber Jacket", "149", "NEW"),
            fallback: true
        },
        {
            name: "Liffey River Joggers",
            description: "Comfortable streetwear paying homage to Dublin's lifeline",
            price: "79",
            category: "BN-CLOTHES",
            tags: ["TRENDING", "men", "tracksuit", "grey"],
            image: generateSVGPlaceholder("Liffey Joggers", "79", "TRENDING"),
            fallback: true
        }
    ];
    
    console.log('✅ Fallback items loaded');
    initializeCarousel();
    startAutoPlay();
}

// Generate SVG placeholder
function generateSVGPlaceholder(name, price, tag) {
    const colors = {
        'FEATURED': '%23D4AF37',
        'NEW': '%2300ff41', 
        'TRENDING': '%23a78bfa',
        'STAFF-PICKS': '%23f59e0b',
        'SALE': '%23f87171'
    };
    
    const tagColor = colors[tag] || '%23D4AF37';
    const bgColor = '%23181824';
    
    return `data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='800' height='500' viewBox='0 0 800 500'%3E%3Crect width='800' height='500' fill='${bgColor}'/%3E%3Ctext x='400' y='200' font-family='Arial' font-size='24' fill='${tagColor}' text-anchor='middle'%3E${name}%3C/text%3E%3Ctext x='400' y='280' font-family='Arial' font-size='28' fill='%23ffffff' text-anchor='middle'%3E€${price}%3C/text%3E%3Ctext x='400' y='320' font-family='Arial' font-size='14' fill='${tagColor}' text-anchor='middle'%3E${tag}%3C/text%3E%3C/svg%3E`;
}

// Create carousel slides with real images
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
        
        // Add error handling for real images
        if (!item.fallback) {
            const img = new Image();
            img.onload = function() {
                console.log(`✅ Real image loaded: ${item.name}`);
            };
            img.onerror = function() {
                console.log(`⚠️ Real image failed, using fallback: ${item.name}`);
                slide.style.backgroundImage = `url('${generateSVGPlaceholder(item.name, item.price, item.tags[0])}')`;
            };
            img.src = item.image;
        }
        
        slide.innerHTML = `
            <div class="slide-overlay"></div>
            <div class="slide-content">
                <span class="slide-tag sbs-tag-${item.tags[0].toLowerCase().replace('-', '')}">${item.tags[0]}</span>
                <h3 class="slide-title">${item.name}</h3>
                <p class="slide-description">${item.description}</p>
                <span class="slide-price">€${item.price}</span>
                ${item.size ? `<span class="slide-size">Size: ${item.size.replace('-', ' ')}</span>` : ''}
                ${!item.fallback ? '<span class="real-item-badge">📸 Real SBS Item</span>' : ''}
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
    console.log(`✅ Carousel initialized with ${slides.length} Dublin items (${dublinItems.filter(i => !i.fallback).length} real Cloudflare images)`);
}

// Rest of the functions remain the same...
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

function startAutoPlay() {
    slideInterval = setInterval(nextSlide, 6000); // 6 seconds for real images
    console.log('▶️ Auto-play started (6s intervals)');
}

function stopAutoPlay() {
    if (slideInterval) {
        clearInterval(slideInterval);
        slideInterval = null;
        console.log('⏹️ Auto-play stopped');
    }
}

function openModal(itemName = '') {
    stopAutoPlay();
    const modal = document.getElementById('contact-modal');
    modal.style.display = 'block';
    
    const interestField = document.querySelector('input[name="interest"]');
    if (interestField && itemName) {
        interestField.value = `Interested in: ${itemName}`;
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

async function submitLead(event) {
    event.preventDefault();
    
    const form = event.target;
    const submitBtn = form.querySelector('.submit-btn');
    const formData = new FormData(form);
    
    submitBtn.disabled = true;
    submitBtn.textContent = '📡 Sending...';
    
    const leadData = {
        name: formData.get('name'),
        email: formData.get('email'),
        phone: formData.get('phone'),
        address: formData.get('address'),
        interest: formData.get('interest') || 'General Dublin streetwear inquiry',
        consent: formData.get('consent') === 'on',
        source: 'dublin-showcase-real-images'
    };
    
    console.log('📧 Submitting lead:', leadData);
    
    try {
        const response = await fetch('http://localhost:9600/api/leads', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify(leadData)
        });
        
        const result = await response.json();
        
        if (response.ok && result.success) {
            form.style.display = 'none';
            document.getElementById('success-msg').style.display = 'block';
            console.log('✅ Lead submitted successfully:', result.leadId);
            setTimeout(closeModal, 3000);
        } else {
            alert(`❌ Error: ${result.error || 'Failed to submit. Please try again.'}`);
            console.error('❌ Lead submission failed:', result.error);
        }
    } catch (error) {
        alert('🔌 Connection error. Please check if the SBS API is running on localhost:9600');
        console.error('❌ Network error:', error);
    } finally {
        submitBtn.disabled = false;
        submitBtn.textContent = 'Send Interest';
    }
}

async function testAPIConnection() {
    try {
        const response = await fetch('http://localhost:9600/api/health');
        if (response.ok) {
            const data = await response.json();
            console.log('✅ SBS API connected:', data.version || 'v1.0');
        } else {
            console.warn('⚠️ SBS API not responding (check localhost:9600)');
        }
    } catch (error) {
        console.warn('⚠️ SBS API connection failed:', error.message);
    }
}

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
        case 'r':
        case 'R':
            // Reload real inventory
            loadRealInventory();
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

console.log('🏪 SBS Dublin Streetwear loaded with real Cloudflare integration');
console.log('🔑 Press R to reload inventory, ← → to navigate, Space for contact');