<script lang="ts">
	import { grain } from '$lib/grain';

	// Port of the app's components/noise_background.tsx: a glowing light beam
	// from the top right plus a film-grain overlay. Purely decorative.
	let {
		class: className = '',
		dim = false,
		vertical = false
	}: {
		class?: string;
		/** weaker glow */
		dim?: boolean;
		/** beam falls straight down from the top center instead of from the top right */
		vertical?: boolean;
	} = $props();

	// every stop is an offset (in deg) from the beam direction --beam;
	// negative = below the beam, positive = above
	const at = (offset: number) => `${180 + offset}deg`;

	const core = 'color-mix(in oklab, white 40%, var(--glow))';
	const dimGlow = 'color-mix(in oklab, var(--glow) 45%, transparent)';
	const blueEdge = 'oklch(0.42 0.1 235 / 0.35)';

	// --beam: direction of the main beam (0deg = up, clockwise); --ray-x/--ray-y: where the rays start
	const rays = `conic-gradient(from calc(var(--beam) - 180deg) at var(--ray-x) var(--ray-y) in oklab,
		transparent 0deg ${at(-42)},
		${blueEdge} ${at(-36)},
		${dimGlow} ${at(-28)},
		${dimGlow} ${at(-20)},
		transparent ${at(-14)} ${at(-12)},
		var(--glow) ${at(-7)},
		${core} ${at(0)},
		var(--glow) ${at(7)},
		${blueEdge} ${at(14)},
		transparent ${at(20)} 360deg)`;

	// fades the rays out along their length
	const fade =
		'radial-gradient(ellipse 110% 130% at var(--fade-x) 0%, #000 25%, rgb(0 0 0 / 0.6) 60%, transparent 95%)';
</script>

<div
	aria-hidden="true"
	class="pointer-events-none isolate overflow-hidden bg-(--bg) {vertical
		? '[--beam:180deg] [--fade-x:50%] [--ray-x:50%] [--ray-y:-8%]'
		: '[--beam:240deg] [--fade-x:100%] [--ray-x:108%] [--ray-y:-12%] portrait:[--beam:212deg] portrait:[--ray-x:115%] portrait:[--ray-y:-6%]'} {className}"
>
	<div
		class="absolute -inset-[10%] blur-[24px] sm:blur-[40px] {dim ? 'opacity-35' : ''}"
		style:background-image={rays}
		style:mask-image={fade}
		style:-webkit-mask-image={fade}
	></div>
	<div
		class="absolute inset-0 opacity-[0.35] mix-blend-overlay"
		style:background-image={grain}
		style:background-size="220px 220px"
	></div>
</div>
