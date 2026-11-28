import tailwindcss from '@tailwindcss/vite';
import adapter from '@sveltejs/adapter-static';
import { sveltekit } from '@sveltejs/kit/vite';
import { defineConfig, loadEnv } from 'vite';

export default defineConfig(({ mode }) => ({
	define: {
		// CTA target, baked in at build time. CI sets it from the TRY_URL repo variable.
		__TRY_URL__: JSON.stringify(loadEnv(mode, '.', 'TRY_').TRY_URL || 'https://app.finanzquest.app/try')
	},
	plugins: [
		tailwindcss(),
		sveltekit({
			compilerOptions: {
				// Force runes mode for the project, except for libraries. Can be removed in svelte 6.
				runes: ({ filename }) => filename.split(/[/\\]/).includes('node_modules') ? undefined : true
			},

			adapter: adapter({ fallback: undefined })
		})
	]
}));
