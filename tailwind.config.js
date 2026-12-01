/** @type {import('tailwindcss').Config} */
export default {
  content: ['./index.html', './src/**/*.{js,ts,jsx,tsx}'],
  theme: {
    extend: {
      colors: {
        charcoal: {
          950: '#0A0A0E',
          900: '#101016',
          850: '#16161F',
          800: '#1C1C27',
          700: '#262633',
          600: '#343444',
          500: '#4A4A5E',
        },
        lime: {
          50: '#F7FFE6',
          100: '#ECFFC7',
          200: '#DFFF94',
          300: '#D0FB5C',
          400: '#B8F02A',
          500: '#9BE014',
          600: '#7AB80B',
          700: '#5C8C0C',
          800: '#446B11',
          900: '#385714',
        },
        grape: {
          100: '#F0E4FF',
          200: '#E1C7FF',
          300: '#C99BFF',
          400: '#AC66FF',
          500: '#9333FF',
          600: '#7C22E0',
          700: '#6518B8',
          800: '#4E138F',
          900: '#36105F',
        },
        punch: {
          100: '#FFE4F2',
          200: '#FFC3E0',
          300: '#FF8FC5',
          400: '#FF559F',
          500: '#FF2D8A',
          600: '#ED1473',
          700: '#C40B59',
          800: '#961047',
          900: '#6B1038',
        },
        success: {
          400: '#4ADE80',
          500: '#22C55E',
          600: '#16A34A',
        },
        warning: {
          400: '#FBBF24',
          500: '#F59E0B',
          600: '#D97706',
        },
        danger: {
          400: '#F87171',
          500: '#EF4444',
          600: '#DC2626',
        },
      },
      fontFamily: {
        display: ['"Archivo Black"', 'system-ui', 'sans-serif'],
        body: ['"Space Grotesk"', 'system-ui', 'sans-serif'],
      },
      animation: {
        'gradient-shift': 'gradient-shift 8s ease infinite',
        'float-slow': 'float-slow 7s ease-in-out infinite',
        'float-slower': 'float-slower 11s ease-in-out infinite',
        'pop-in': 'pop-in 0.45s cubic-bezier(0.34, 1.56, 0.64, 1) both',
        'slide-up': 'slide-up 0.5s cubic-bezier(0.34, 1.56, 0.64, 1) both',
        'ticker': 'ticker 24s linear infinite',
        'pulse-glow': 'pulse-glow 2.4s ease-in-out infinite',
        'shake': 'shake 0.5s ease-in-out',
        'card-enter': 'card-enter 0.35s cubic-bezier(0.34, 1.56, 0.64, 1) both',
        'card-buy': 'card-buy 0.45s ease-out both',
        'card-skip': 'card-skip 0.4s ease-in both',
        'trophy-bounce': 'trophy-bounce 1.2s ease-in-out infinite',
        'wheel-glow': 'wheel-glow 2.4s ease-in-out infinite',
        'mystery-pulse': 'mystery-pulse 1.1s ease-in-out infinite',
      },
      keyframes: {
        'gradient-shift': {
          '0%, 100%': { backgroundPosition: '0% 50%' },
          '50%': { backgroundPosition: '100% 50%' },
        },
        'float-slow': {
          '0%, 100%': { transform: 'translateY(0) rotate(-3deg)' },
          '50%': { transform: 'translateY(-14px) rotate(3deg)' },
        },
        /* Use --tw-translate-* so float animations compose with Tailwind translate utilities
           (e.g. left-1/2 -translate-x-1/2) instead of wiping them and causing overflow. */
        'float-slower': {
          '0%, 100%': { transform: 'translate(var(--tw-translate-x, 0), var(--tw-translate-y, 0)) rotate(4deg)' },
          '50%': { transform: 'translate(var(--tw-translate-x, 0), calc(var(--tw-translate-y, 0px) - 22px)) rotate(-4deg)' },
        },
        'pop-in': {
          '0%': { opacity: '0', transform: 'scale(0.6)' },
          '100%': { opacity: '1', transform: 'scale(1)' },
        },
        'slide-up': {
          '0%': { opacity: '0', transform: 'translateY(24px)' },
          '100%': { opacity: '1', transform: 'translateY(0)' },
        },
        'ticker': {
          '0%': { transform: 'translateX(0)' },
          '100%': { transform: 'translateX(-50%)' },
        },
        'pulse-glow': {
          '0%, 100%': { boxShadow: '0 0 20px rgba(184, 240, 42, 0.35)' },
          '50%': { boxShadow: '0 0 44px rgba(184, 240, 42, 0.65)' },
        },
        'shake': {
          '0%, 100%': { transform: 'translateX(0)' },
          '25%': { transform: 'translateX(-6px)' },
          '75%': { transform: 'translateX(6px)' },
        },
        'card-enter': {
          '0%': { opacity: '0', transform: 'translateY(28px) scale(0.94)' },
          '100%': { opacity: '1', transform: 'translateY(0) scale(1)' },
        },
        'card-buy': {
          '0%': { transform: 'translateX(0) scale(1)', opacity: '1' },
          '100%': { transform: 'translateX(120%) rotate(12deg) scale(0.9)', opacity: '0' },
        },
        'card-skip': {
          '0%': { transform: 'translateX(0) scale(1)', opacity: '1' },
          '100%': { transform: 'translateX(-120%) rotate(-12deg) scale(0.9)', opacity: '0' },
        },
        'trophy-bounce': {
          '0%, 100%': { transform: 'translateY(0) rotate(-4deg)' },
          '50%': { transform: 'translateY(-8px) rotate(4deg)' },
        },
        'wheel-glow': {
          '0%, 100%': { boxShadow: '0 0 28px rgba(184,240,42,0.35), 0 0 60px rgba(147,51,255,0.25)' },
          '50%': { boxShadow: '0 0 44px rgba(184,240,42,0.55), 0 0 80px rgba(147,51,255,0.4)' },
        },
        'mystery-pulse': {
          '0%, 100%': { transform: 'scale(1)', filter: 'brightness(1)' },
          '50%': { transform: 'scale(1.06)', filter: 'brightness(1.25)' },
        },
      },
    },
  },
  plugins: [],
};
