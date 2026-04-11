const root = document.documentElement;
const hero = document.querySelector('.hero-card');
const title = document.querySelector('.hero-copy .title');
const panels = document.querySelectorAll('.panel');
const tiltTargets = document.querySelectorAll('.project-card, .cert-item, .art-card');
const navLinks = document.querySelectorAll('.nav-link[href^="#"]');
const revealItems = document.querySelectorAll('.reveal');
const prefersReducedMotion = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
const heroMetaLine = document.getElementById('hero-meta-line');
const footerYear = document.getElementById('footer-year');
const lightbox = document.getElementById('lightbox');
const lightboxImage = document.getElementById('lightbox-image');
const lightboxTriggers = document.querySelectorAll('.lightbox-trigger');

let glitchIntervalId = null;
let rafId = null;
let clockIntervalId = null;
let lastFocusedTrigger = null;
let isMobile = window.innerWidth <= 640;
let isDesktopFx = window.innerWidth > 860;

function updateViewportFlags() {
  isMobile = window.innerWidth <= 640;
  isDesktopFx = window.innerWidth > 860;
}

function runMicroIntro() {
  if (prefersReducedMotion || isMobile) {
    document.body.classList.remove('is-intro');
    document.body.classList.add('intro-ready');
    return;
  }

  document.body.classList.add('is-intro');

  window.requestAnimationFrame(() => {
    window.requestAnimationFrame(() => {
      document.body.classList.add('intro-ready');

      window.setTimeout(() => {
        document.body.classList.remove('is-intro');
      }, 900);
    });
  });
}

function getCertTargetId() {
  return window.innerWidth <= 640 ? 'certifications-mobile' : 'certifications';
}

function setActiveNav(id) {
  const normalizedId = id === 'certifications-mobile' ? 'certifications' : id;

  navLinks.forEach((link) => {
    const linkHref = link.getAttribute('href');
    const isCertLink = linkHref === '#certifications';
    const isActive = isCertLink
      ? normalizedId === 'certifications'
      : linkHref === `#${normalizedId}`;

    link.classList.toggle('active', isActive);

    if (isActive) {
      link.setAttribute('aria-current', 'page');
    } else {
      link.removeAttribute('aria-current');
    }
  });
}

function preloadLightboxImages() {
  document.querySelectorAll('.lightbox-trigger').forEach((trigger) => {
    const src = trigger.dataset.lightboxSrc;
    if (!src) return;
    const img = new Image();
    img.src = src;
  });
}

function getCurrentSection() {
  const scrollY = window.scrollY;
  let currentId = 'top';

  const dynamicSections = [
    'top',
    'projects',
    getCertTargetId(),
    'illustrations'
  ];

  for (const id of dynamicSections) {
    const el = document.getElementById(id);
    if (!el) continue;

    const top = el.offsetTop - 150;
    if (scrollY >= top) {
      currentId = id;
    }
  }

  return currentId;
}

function updateActiveNavFromScroll() {
  setActiveNav(getCurrentSection());
}

function updateScrollProgress() {
  const scrollTop = window.scrollY;
  const docHeight = document.documentElement.scrollHeight - window.innerHeight;
  const progress = docHeight > 0 ? Math.min((scrollTop / docHeight) * 100, 100) : 0;
  root.style.setProperty('--scroll-progress', `${progress}%`);
}

function createImageFallback(img) {
  if (!img || img.dataset.fallbackApplied === 'true') return;
  img.dataset.fallbackApplied = 'true';

  const fallback = document.createElement('div');
  fallback.className = 'img-fallback';
  fallback.textContent = img.dataset.fallback || 'image';

  if (img.classList.contains('project-image') || img.classList.contains('art-image')) {
    fallback.style.borderRadius = '18px';
    fallback.style.height = '100%';
    fallback.style.minHeight = '220px';
  }

  if (img.closest('.profile-art') || img.closest('.bugbanner2-art')) {
    fallback.style.width = '100%';
    fallback.style.height = '100%';
  }

  if (img.closest('.hero-media')) {
    fallback.style.position = 'absolute';
    fallback.style.inset = '0';
  }

  const imageWrap = img.closest('.project-image-wrap, .art-image-wrap');
  if (imageWrap) {
    imageWrap.innerHTML = '';
    imageWrap.appendChild(fallback);
    return;
  }

  const bugBanner2Wrap = img.closest('.bugbanner2-art');
  if (bugBanner2Wrap) {
    bugBanner2Wrap.innerHTML = '';
    bugBanner2Wrap.appendChild(fallback);
    return;
  }

  const profileWrap = img.closest('.profile-art');
  if (profileWrap) {
    profileWrap.innerHTML = '';
    profileWrap.appendChild(fallback);
    return;
  }

  img.replaceWith(fallback);
}

function attachImageFallbacks() {
  document.querySelectorAll('img[data-fallback]').forEach((img) => {
    if (img.complete && img.naturalWidth === 0) {
      createImageFallback(img);
      return;
    }

    img.addEventListener('error', () => createImageFallback(img), { once: true });
  });
}

function updateHawaiiTime() {
  if (!heroMetaLine) return;

  const formatter = new Intl.DateTimeFormat('en-US', {
    timeZone: 'Pacific/Honolulu',
    hour: 'numeric',
    minute: '2-digit',
    hour12: true
  });

  heroMetaLine.textContent = `REMOTE · HAWAII, US · ${formatter.format(new Date())}`;
}

function addTilt(targets, maxTilt = 6) {
  if (prefersReducedMotion) return;

  targets.forEach((target) => {
    target.addEventListener('pointermove', (e) => {
      if (!isDesktopFx) return;

      const rect = target.getBoundingClientRect();
      const x = e.clientX - rect.left;
      const y = e.clientY - rect.top;

      const rotateY = ((x / rect.width) - 0.5) * (maxTilt * 2);
      const rotateX = (((y / rect.height) - 0.5) * (maxTilt * 2)) * -1;

      target.style.transform = `perspective(900px) rotateX(${rotateX}deg) rotateY(${rotateY}deg) translateY(-2px)`;
    }, { passive: true });

    target.addEventListener('pointerleave', () => {
      target.style.transform = '';
    });
  });
}

function openLightbox(src, alt) {
  if (!lightbox || !lightboxImage) return;

  lightbox.classList.add('open');
  lightbox.setAttribute('aria-hidden', 'false');
  document.body.classList.add('lightbox-open');

  lightboxImage.alt = alt || 'Expanded artwork';
  lightboxImage.src = src;
}

function closeLightbox() {
  if (!lightbox || !lightboxImage) return;

  lightbox.classList.remove('open');
  lightbox.setAttribute('aria-hidden', 'true');
  document.body.classList.remove('lightbox-open');

  window.setTimeout(() => {
    lightboxImage.src = '';
    lightboxImage.alt = '';
  }, 180);

  if (lastFocusedTrigger) {
    lastFocusedTrigger.focus();
  }
}

function attachLightbox() {
  lightboxTriggers.forEach((trigger) => {
    trigger.addEventListener('click', () => {
      const src = trigger.dataset.lightboxSrc;
      const alt = trigger.dataset.lightboxAlt || 'Expanded artwork';
      if (!src) return;

      lastFocusedTrigger = trigger;
      openLightbox(src, alt);
    });
  });

  if (lightbox) {
    lightbox.addEventListener('click', (e) => {
      if (e.target instanceof HTMLElement && e.target.hasAttribute('data-lightbox-close')) {
        closeLightbox();
      }
    });
  }

  window.addEventListener('keydown', (e) => {
    if (e.key === 'Escape' && lightbox && lightbox.classList.contains('open')) {
      closeLightbox();
    }
  });
}

function attachNavRouting() {
  const certNav = document.querySelector('.nav-link[href="#certifications"]');
  if (!certNav) return;

  certNav.addEventListener('click', (e) => {
    e.preventDefault();
    const target = document.getElementById(getCertTargetId());
    if (!target) return;

    target.scrollIntoView({ behavior: 'smooth', block: 'start' });
    history.replaceState(null, '', '#certifications');
    setActiveNav('certifications');
  });
}

function pulseGlitch() {
  if (!title || prefersReducedMotion || isMobile) return;

  title.classList.add('glitching');

  const duration = 150 + Math.random() * 140;
  window.setTimeout(() => {
    title.classList.remove('glitching');
  }, duration);
}

function startGlitchInterval() {
  if (glitchIntervalId) {
    window.clearInterval(glitchIntervalId);
    glitchIntervalId = null;
  }

  if (!prefersReducedMotion && !isMobile && title) {
    glitchIntervalId = window.setInterval(() => {
      if (Math.random() > 0.42) pulseGlitch();
    }, 2800);
  }
}

function handlePointerAmbientMove(e) {
  if (!isDesktopFx) return;

  const x = (e.clientX / window.innerWidth) * 100;
  const y = (e.clientY / window.innerHeight) * 100;
  root.style.setProperty('--mouse-x', `${x}%`);
  root.style.setProperty('--mouse-y', `${y}%`);
}

function handleHeroPointerMove(e) {
  if (!hero || !isDesktopFx) return;

  const rect = hero.getBoundingClientRect();
  const x = e.clientX - rect.left;
  const y = e.clientY - rect.top;

  const moveX = (x / rect.width - 0.5) * 14;
  const moveY = (y / rect.height - 0.5) * 10;

  root.style.setProperty('--hero-shift-x', `${moveX * -0.45}px`);
  root.style.setProperty('--hero-shift-y', `${moveY * -0.45}px`);
  root.style.setProperty('--hero-copy-x', `${moveX * 0.55}px`);
  root.style.setProperty('--hero-copy-y', `${moveY * 0.55}px`);
}

function handleHeroPointerLeave() {
  root.style.setProperty('--hero-shift-x', '0px');
  root.style.setProperty('--hero-shift-y', '0px');
  root.style.setProperty('--hero-copy-x', '0px');
  root.style.setProperty('--hero-copy-y', '0px');
}

function attachDesktopEffects() {
  if (prefersReducedMotion || !isDesktopFx) return;

  document.addEventListener('pointermove', handlePointerAmbientMove, { passive: true });

  if (hero) {
    hero.addEventListener('pointermove', handleHeroPointerMove, { passive: true });
    hero.addEventListener('pointerleave', handleHeroPointerLeave);
  }

  panels.forEach((panel) => {
    const glow = panel.querySelector('.panel-glow');
    if (!glow) return;

    panel.addEventListener('pointermove', (e) => {
      if (!isDesktopFx) return;

      const rect = panel.getBoundingClientRect();
      const x = e.clientX - rect.left;
      const y = e.clientY - rect.top;
      glow.style.background = `radial-gradient(circle at ${x}px ${y}px, rgba(225, 29, 72, 0.16), transparent 34%)`;
      glow.style.opacity = '1';
    }, { passive: true });

    panel.addEventListener('pointerleave', () => {
      glow.style.opacity = '0';
    });
  });

  addTilt(tiltTargets, 5.5);
}

function attachRevealObserver() {
  if (!prefersReducedMotion && 'IntersectionObserver' in window) {
    const revealObserver = new IntersectionObserver((entries) => {
      entries.forEach((entry) => {
        if (entry.isIntersecting) {
          entry.target.classList.add('visible');
          revealObserver.unobserve(entry.target);
        }
      });
    }, {
      threshold: 0.14,
      rootMargin: '0px 0px -30px 0px'
    });

    revealItems.forEach((item, index) => {
      item.style.transitionDelay = `${Math.min(index * 40, 280)}ms`;
      revealObserver.observe(item);
    });
  } else {
    revealItems.forEach((item) => item.classList.add('visible'));
  }
}

function handleScroll() {
  if (rafId) return;

  rafId = window.requestAnimationFrame(() => {
    updateActiveNavFromScroll();
    updateScrollProgress();
    rafId = null;
  });
}

updateViewportFlags();
runMicroIntro();
attachImageFallbacks();
preloadLightboxImages();
updateActiveNavFromScroll();
updateScrollProgress();
updateHawaiiTime();
attachLightbox();
attachNavRouting();
attachDesktopEffects();
attachRevealObserver();
startGlitchInterval();

if (footerYear) {
  footerYear.textContent = new Date().getFullYear();
}

clockIntervalId = window.setInterval(updateHawaiiTime, 60000);

window.addEventListener('scroll', handleScroll, { passive: true });

window.addEventListener('resize', () => {
  updateViewportFlags();
  handleScroll();
  updateHawaiiTime();
  startGlitchInterval();

  if (!isDesktopFx) {
    handleHeroPointerLeave();
    root.style.setProperty('--mouse-x', '50%');
    root.style.setProperty('--mouse-y', '50%');
  }
}, { passive: true });

window.addEventListener('hashchange', () => {
  const id = window.location.hash.replace('#', '') || 'top';
  setActiveNav(id);
});

window.addEventListener('pagehide', () => {
  if (glitchIntervalId) window.clearInterval(glitchIntervalId);
  if (clockIntervalId) window.clearInterval(clockIntervalId);
  if (rafId) window.cancelAnimationFrame(rafId);
});