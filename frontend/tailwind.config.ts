import type { Config } from "tailwindcss";
import plugin from "tailwindcss/plugin";
import tailwindcssAnimate from "tailwindcss-animate";

const config: Config = {
  content: [
    "./app/**/*.{ts,tsx}",
    "./components/**/*.{ts,tsx}",
    "./lib/**/*.{ts,tsx}",
    "./ui/**/*.{ts,tsx}",
    "./pages/**/*.{ts,tsx}",
    "./src/**/*.{ts,tsx}"
  ],
  darkMode: ["class"],
  theme: {
    container: {
      center: true,
      padding: "2rem",
      screens: {
        "2xl": "1400px"
      }
    },
    extend: {
      colors: {
        border: "hsl(var(--border))",
        input: "hsl(var(--input))",
        ring: "hsl(var(--ring))",
        background: "hsl(var(--background))",
        foreground: "hsl(var(--foreground))",
        primary: {
          DEFAULT: "hsl(var(--primary))",
          foreground: "hsl(var(--primary-foreground))"
        },
        secondary: {
          DEFAULT: "hsl(var(--secondary))",
          foreground: "hsl(var(--secondary-foreground))"
        },
        destructive: {
          DEFAULT: "hsl(var(--destructive))",
          foreground: "hsl(var(--destructive-foreground))"
        },
        muted: {
          DEFAULT: "hsl(var(--muted))",
          foreground: "hsl(var(--muted-foreground))"
        },
        accent: {
          DEFAULT: "hsl(var(--accent))",
          foreground: "hsl(var(--accent-foreground))"
        },
        popover: {
          DEFAULT: "hsl(var(--popover))",
          foreground: "hsl(var(--popover-foreground))"
        },
        card: {
          DEFAULT: "hsl(var(--card))",
          foreground: "hsl(var(--card-foreground))"
        }
      },
      borderRadius: {
        lg: "var(--radius)",
        md: "calc(var(--radius) - 2px)",
        sm: "calc(var(--radius) - 4px)"
      },
      fontFamily: {
        sans: ['var(--font-sans)', 'system-ui', 'sans-serif'],
        mono: ['var(--font-mono)', 'ui-monospace', 'SFMono-Regular']
      },
      keyframes: {
        "accordion-down": {
          from: { height: "0" },
          to: { height: "var(--radix-accordion-content-height)" }
        },
        "accordion-up": {
          from: { height: "var(--radix-accordion-content-height)" },
          to: { height: "0" }
        }
      },
      animation: {
        "accordion-down": "accordion-down 0.2s ease-out",
        "accordion-up": "accordion-up 0.2s ease-out"
      }
    }
  },
  plugins: [
    tailwindcssAnimate,
    plugin(({ addBase }) => {
      addBase({
        ":root": {
          "--background": "0 0% 100%",
          "--foreground": "240 10% 3.9%",
          "--card": "0 0% 100%",
          "--card-foreground": "240 10% 3.9%",
          "--popover": "0 0% 100%",
          "--popover-foreground": "240 10% 3.9%",
          "--primary": "142 76% 36%",
          "--primary-foreground": "355 100% 97%",
          "--secondary": "142 50% 96%",
          "--secondary-foreground": "142 76% 36%",
          "--muted": "240 4.8% 95.9%",
          "--muted-foreground": "240 3.8% 46.1%",
          "--accent": "142 76% 36%",
          "--accent-foreground": "0 0% 100%",
          "--destructive": "0 84% 60%",
          "--destructive-foreground": "0 0% 100%",
          "--border": "240 5.9% 90%",
          "--input": "240 5.9% 90%",
          "--ring": "142 76% 36%",
          "--radius": "0.75rem"
        },
        ".dark": {
          "--background": "240 10% 3.9%",
          "--foreground": "0 0% 100%",
          "--card": "240 10% 3.9%",
          "--card-foreground": "0 0% 100%",
          "--popover": "240 10% 3.9%",
          "--popover-foreground": "0 0% 100%",
          "--primary": "142 70% 45%",
          "--primary-foreground": "240 10% 3.9%",
          "--secondary": "240 3.7% 15.9%",
          "--secondary-foreground": "0 0% 100%",
          "--muted": "240 3.7% 15.9%",
          "--muted-foreground": "240 5% 64.9%",
          "--accent": "142 70% 45%",
          "--accent-foreground": "240 10% 3.9%",
          "--destructive": "0 63% 35%",
          "--destructive-foreground": "0 85.7% 97.3%",
          "--border": "240 3.7% 25.9%",
          "--input": "240 3.7% 25.9%",
          "--ring": "142 70% 45%",
          "--radius": "0.75rem"
        }
      });
    })
  ]
};

export default config;
