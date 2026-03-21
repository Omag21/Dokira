// static/js/i18n/index.js
class I18nManager {
    constructor(config = {}) {
        this.defaultLang = config.defaultLang || 'fr';
        this.currentLang = localStorage.getItem('app_lang') || this.defaultLang;
        this.translations = {};
        this.observers = new Set();
        this.initialized = false;
    }

    async init() {
        if (this.initialized) return;
        
        try {
            await this.loadLanguage(this.currentLang);
            this.setupLanguageSelector();
            this.initialized = true;
            
            // Détecter la langue du navigateur
            this.detectBrowserLanguage();
            
            console.log(`I18n initialized with language: ${this.currentLang}`);
        } catch (error) {
            console.error('Failed to initialize i18n:', error);
        }
    }

    async loadLanguage(langCode) {
        try {
            const response = await fetch(`/static/js/i18n/locales/${langCode}.json`);
            
            if (!response.ok) {
                throw new Error(`Language file not found: ${langCode}`);
            }
            
            this.translations = await response.json();
            this.currentLang = langCode;
            localStorage.setItem('app_lang', langCode);
            
            // Notifier les observateurs
            this.notifyObservers();
            
            return true;
        } catch (error) {
            console.warn(`Failed to load language ${langCode}, falling back to ${this.defaultLang}:`, error);
            
            if (langCode !== this.defaultLang) {
                return this.loadLanguage(this.defaultLang);
            }
            
            // Fallback minimal
            this.translations = {
                'app_name': 'Dokira',
                'loading': 'Chargement...'
            };
            return false;
        }
    }

    detectBrowserLanguage() {
        const browserLang = navigator.language.split('-')[0];
        const supportedLangs = ['fr', 'en', 'es', 'pt'];
        
        if (supportedLangs.includes(browserLang) && browserLang !== this.defaultLang) {
            this.changeLanguage(browserLang);
        }
    }

    setupLanguageSelector() {
        const selector = document.getElementById('languageSelect');
        if (!selector) return;

        selector.value = this.currentLang;
        
        // Un seul écouteur d'événement
        selector.removeEventListener('change', this.handleLanguageChange);
        this.handleLanguageChange = (e) => this.changeLanguage(e.target.value);
        selector.addEventListener('change', this.handleLanguageChange);
    }

    async changeLanguage(langCode) {
        if (langCode === this.currentLang) return;
        
        // Afficher un indicateur de chargement
        this.showLoadingIndicator();
        
        await this.loadLanguage(langCode);
        await this.updatePageContent();
        
        // Mettre à jour l'URL si nécessaire (pour le SEO)
        this.updateURL(langCode);
        
        // Envoyer l'événement personnalisé
        window.dispatchEvent(new CustomEvent('app:languageChanged', {
            detail: { lang: langCode }
        }));
    }

    async updatePageContent() {
        // 1. Traduire les éléments statiques
        this.translateStaticElements();
        
        // 2. Notifier les composants dynamiques
        await this.notifyComponents();
        
        // 3. Traduire le titre de la page
        document.title = this.t('page_title') || document.title;
    }

    translateStaticElements() {
        // Traduire les éléments avec data-i18n
        document.querySelectorAll('[data-i18n]').forEach(el => {
            const key = el.getAttribute('data-i18n');
            const translation = this.t(key);
            if (translation) {
                if (el.tagName === 'INPUT' || el.tagName === 'TEXTAREA') {
                    el.placeholder = translation;
                } else if (el.tagName === 'IMG') {
                    el.alt = translation;
                } else {
                    el.textContent = translation;
                }
            }
        });

        // Traduire les attributs avec data-i18n-[attr]
        ['title', 'aria-label', 'alt'].forEach(attr => {
            document.querySelectorAll(`[data-i18n-${attr}]`).forEach(el => {
                const key = el.getAttribute(`data-i18n-${attr}`);
                const translation = this.t(key);
                if (translation) el.setAttribute(attr, translation);
            });
        });
    }

    async notifyComponents() {
        // Pour les frameworks comme Vue/React, on déclencherait une mise à jour
        // Pour du vanilla JS, on peut utiliser un pattern d'observateur
        
        // Exemple avec des composants enregistrés
        this.observers.forEach(callback => callback(this.currentLang));
    }

    // Méthode helper pour les traductions
    t(key, params = {}) {
        let translation = this.translations[key];
        
        if (!translation) {
            console.warn(`Translation key not found: ${key}`);
            return key; // Retourner la clé comme fallback
        }
        
        // Remplacer les variables
        Object.entries(params).forEach(([param, value]) => {
            translation = translation.replace(new RegExp(`{{${param}}}`, 'g'), value);
        });
        
        return translation;
    }

    // Gestion des observateurs
    subscribe(callback) {
        this.observers.add(callback);
        return () => this.observers.delete(callback);
    }

    notifyObservers() {
        this.observers.forEach(callback => callback(this.currentLang));
    }

    // Utilitaires
    showLoadingIndicator() {
        // Implémenter un indicateur de chargement élégant
        const loader = document.createElement('div');
        loader.className = 'language-loader';
        loader.innerHTML = '<div class="spinner"></div>';
        document.body.appendChild(loader);
        
        setTimeout(() => loader.remove(), 500);
    }

    updateURL(langCode) {
        // Pour les applications SPA avec routing
        const url = new URL(window.location);
        url.searchParams.set('lang', langCode);
        window.history.replaceState({}, '', url);
    }

    // API publique
    getCurrentLang() {
        return this.currentLang;
    }

    getAvailableLanguages() {
        return [
            { code: 'fr', name: 'Français', flag: '🇫🇷' },
            { code: 'en', name: 'English', flag: '🇬🇧' },
            { code: 'es', name: 'Español', flag: '🇪🇸' },
            { code: 'pt', name: 'Português', flag: '🇵🇹' }
        ];
    }
}

// Singleton exportable
const i18n = new I18nManager({
    defaultLang: 'fr',
    fallbackLang: 'en'
});

// Initialisation automatique
i18n.init();

export default i18n;