/** @type {import('tailwindcss').Config} */
export default {
  content: [
    "./index.html",
    "./src/**/*.{js,ts,jsx,tsx}",
  ],
  theme: {
    extend: {
      colors: {
        // Merhaba brand palette — update after design finalization
        primary: {
          50:  '#f0f9f4',
          100: '#d9f0e3',
          500: '#2d8a5f',
          600: '#1f6b48',
          700: '#165238',
          900: '#0a2a1e',
        },
        accent: {
          500: '#c4973a',
          600: '#a67c2e',
        },
      },
      fontFamily: {
        sans: ['Inter', 'system-ui', 'sans-serif'],
      },
    },
  },
  plugins: [],
}
