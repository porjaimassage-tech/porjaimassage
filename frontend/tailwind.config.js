/** @type {import('tailwindcss').Config} */
module.exports = {
  content: ["./*.html", "./js/**/*.js"],
  theme: {
    extend: {
      fontFamily: {
        sans: ['Prompt', 'Noto Sans SC', 'Noto Sans KR', 'Noto Sans JP', 'sans-serif'],
      },
      colors: {
        thai: {
          base: '#b6d998',      // Pastel Green - Services section
          primary: '#5c2100',   // Dark Brown - Primary/Action
          dark: '#414413',      // Brown - Dark Text/Footer
          accent: '#87682a',    // Golden Brown - Accent/Highlight
          light: '#a8b26d',     // Light Olive - Decorative
          cream: '#c4ffc8',     // Light Mint - About/Booking sections
          olive: '#988d49',     // Olive - Secondary elements
          sage: '#b6d998'       // Pastel Green - Alternate bg
        }
      }
    }
  },
  plugins: [],
}
