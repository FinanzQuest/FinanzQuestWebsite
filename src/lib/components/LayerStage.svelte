<script lang="ts">
	import type { Snippet } from 'svelte';

	let {
		label,
		height = 520,
		mirror = false,
		/** dark ambient shadow around the plane, for stages that sit on the glowing page background */
		ambient = false,
		children
	}: { label: string; height?: number; mirror?: boolean; ambient?: boolean; children: Snippet } = $props();

	// Hover lift fades out with the distance (in screen px) between cursor and layer center.
	const FALLOFF = 170;
	// Max extra tilt (deg) of the whole plane towards the cursor.
	const TILT = 3;
	// Resting plane scale is fitted to the column (30% larger than the original .88 at most).
	const MAX_SCALE = 1.14;
	// Visual width of the tilted plane per unit of scale (620px plane + perspective/tilt).
	const VISUAL_W = 663;
	// Lift is quantised so tiny cursor moves don't restart transitions.
	const STEPS = 40;

	type Item = {
		el: HTMLElement;
		z: number;
		/** how far hover raises the layer, as a multiple of its resting z */
		liftScale: number;
		cx: number;
		cy: number;
		rect: DOMRect;
		lift: number;
		drop: HTMLElement | null;
		glare: HTMLElement | null;
		rim: HTMLElement | null;
	};

	let stage: HTMLDivElement;
	let plane: HTMLDivElement;
	let items: Item[] = [];
	let stageRect: DOMRect;
	let baseScale = MAX_SCALE;
	// mirrored stages lean the other way (right instead of left)
	const sign = () => (mirror ? -1 : 1);
	let raf = 0;
	let px = 0;
	let py = 0;

	function reducedMotion() {
		return matchMedia('(prefers-reduced-motion: reduce)').matches;
	}

	// All reads happen once on enter; pointer moves only write (no layout thrash).
	function measure() {
		stageRect = stage.getBoundingClientRect();
		baseScale = parseFloat(stage.style.getPropertyValue('--s')) || (matchMedia('(max-width: 820px)').matches ? 0.55 : MAX_SCALE);
		items = [...plane.querySelectorAll<HTMLElement>('.layer')].map((el) => {
			const rect = el.getBoundingClientRect();
			return {
				el,
				z: parseFloat(el.style.getPropertyValue('--z')) || 0,
				liftScale: parseFloat(el.dataset.lift ?? '') || 1,
				cx: rect.left + rect.width / 2,
				cy: rect.top + rect.height / 2,
				rect,
				lift: 0,
				drop: el.querySelector(':scope > .drop'),
				glare: el.querySelector(':scope > .glare'),
				rim: el.querySelector(':scope > .rim')
			};
		});
	}

	function setLift(it: Item, lift: number) {
		const q = Math.round(lift * STEPS) / STEPS;
		if (q === it.lift) return;
		it.lift = q;
		// transform/opacity only: animated by the compositor, nothing inherits from them
		it.el.style.transform = `translateZ(${(it.z * (1 + q * it.liftScale)).toFixed(1)}px)`;
		if (it.glare) it.glare.style.opacity = String((0.35 + 0.65 * q).toFixed(3));
		if (it.rim) it.rim.style.opacity = String(0.2 + 0.8 * q);
		if (it.drop)
			it.drop.style.transform = `translateZ(-1px) translateY(${(q * 14).toFixed(1)}px) scale(${(1 + q * 0.04).toFixed(3)})`;
	}

	function frame() {
		raf = 0;
		for (const it of items) {
			const d = Math.hypot(px - it.cx, py - it.cy);
			setLift(it, Math.exp(-((d / FALLOFF) ** 2)));
			if (it.glare && it.rim) {
				const gx = Math.min(1, Math.max(0, (px - it.rect.left) / it.rect.width)) * 100;
				const gy = Math.min(1, Math.max(0, (py - it.rect.top) / it.rect.height)) * 100;
				it.glare.style.setProperty('--gx', `${gx.toFixed(1)}%`);
				it.glare.style.setProperty('--gy', `${gy.toFixed(1)}%`);
				it.rim.style.setProperty('--gx', `${gx.toFixed(1)}%`);
				it.rim.style.setProperty('--gy', `${gy.toFixed(1)}%`);
			}
		}
		const nx = Math.min(1, Math.max(-1, (px - stageRect.left - stageRect.width / 2) / (stageRect.width / 2)));
		const ny = Math.min(1, Math.max(-1, (py - stageRect.top - stageRect.height / 2) / (stageRect.height / 2)));
		plane.style.transform = `rotateX(${(23 - ny * TILT).toFixed(2)}deg) rotateY(${(sign() * -13 + nx * TILT).toFixed(2)}deg) rotateZ(${sign() * 9}deg) scale(${baseScale})`;
	}

	function onEnter(e: PointerEvent) {
		if (e.pointerType === 'touch' || reducedMotion()) return;
		measure();
	}

	function onMove(e: PointerEvent) {
		if (e.pointerType === 'touch' || !items.length) return;
		px = e.clientX;
		py = e.clientY;
		// at most one style write pass per frame
		if (!raf) raf = requestAnimationFrame(frame);
	}

	function onLeave() {
		if (raf) cancelAnimationFrame(raf);
		raf = 0;
		for (const it of items) {
			it.el.style.removeProperty('transform');
			it.glare?.style.removeProperty('opacity');
			it.rim?.style.removeProperty('opacity');
			it.drop?.style.removeProperty('transform');
		}
		items = [];
		plane.style.removeProperty('transform');
	}

	// Give every visible surface (anything with a fill or border) a thickness, a
	// sheen and a drop shadow. Text-only layers stay flat.
	function addMaterial() {
		for (const el of plane.querySelectorAll<HTMLElement>('.layer:not(.l0)')) {
			const cs = getComputedStyle(el);
			const filled = !/rgba?\(\s*\d+,\s*\d+,\s*\d+,\s*0\s*\)|transparent/.test(cs.backgroundColor);
			const bordered = parseFloat(cs.borderTopWidth) > 0;
			if (!filled && !bordered) continue;
			const radius = Math.min(parseFloat(cs.borderTopLeftRadius) || 0, el.offsetWidth / 2, el.offsetHeight / 2);
			el.style.setProperty('--r', `${radius}px`);
			el.classList.add('solid');
			// layers with a raised lift carry their shadow themselves: a separate .drop
			// one pixel behind drifts out of line at large heights and leaves artifacts
			const ownShadow = (parseFloat(el.dataset.lift ?? '') || 1) !== 1;
			if (ownShadow) el.classList.add('own-shadow');
			for (const cls of [...(ownShadow ? ['back'] : ['drop']), 'face top', 'face bottom', 'face left', 'face right', 'sheen', 'glare', 'rim']) {
				const part = document.createElement('i');
				part.className = cls;
				el.appendChild(part);
			}
		}
	}

	$effect(() => {
		addMaterial();
		// Fit the plane to its column: scale (and stage height) follow the available width, so it
		// is as large as possible without crowding the text or running off a narrow screen.
		const ro = new ResizeObserver(([entry]) => {
			const wide = innerWidth > 820;
			// Overflow is only allowed on the outer side (away from the text), as far as the page margin
			// permits; on single-column layouts the plane stays centered with a small allowance.
			const rect = stage.getBoundingClientRect();
			const outer = mirror ? rect.left : innerWidth - rect.right;
			const allow = wide ? Math.max(0, Math.min(outer, 84)) : 24;
			const scale = Math.min(MAX_SCALE, Math.max(0.4, (entry.contentRect.width + allow) / VISUAL_W));
			stage.style.setProperty('--s', scale.toFixed(3));
			// single column: the tilted plane is ~500px tall per unit of scale, so trim the slack above/below
			const fitH = wide ? 440 * scale * 1.05 + 70 : 500 * scale + 16;
			stage.style.setProperty('--fit-h', `${Math.round(fitH)}px`);
			// shift outward by half the overflow so none of it lands on the text side
			const overflow = Math.max(0, VISUAL_W * scale - entry.contentRect.width);
			stage.style.setProperty('--dx', `${wide ? (mirror ? -1 : 1) * overflow / 2 : 0}px`);
		});
		ro.observe(stage);
		return () => {
			ro.disconnect();
			if (raf) cancelAnimationFrame(raf);
		};
	});
</script>

<div
	bind:this={stage}
	class="stage"
	role="img"
	aria-label={label}
	style="--stage-h:{height}px"
	onpointerenter={onEnter}
	onpointermove={onMove}
	onpointerleave={onLeave}
>
	<div bind:this={plane} class="plane" class:mirror>
		<div class="layer l0" class:ambient aria-hidden="true">
			<i class="sheen"></i><i class="glare"></i><i class="rim"></i>
		</div>
		{@render children()}
	</div>
</div>

<style>
	.stage {
		height: var(--fit-h, var(--stage-h));
		user-select: none;
		-webkit-user-select: none;
		display: flex;
		align-items: center;
		justify-content: center;
		perspective: 1800px;
		/* the tilted plane may poke out of the stage box; keep that from affecting layout */
		contain: layout style;
	}
	.plane {
		position: relative;
		flex: none;
		width: 620px;
		height: 440px;
		transform-style: preserve-3d;
		transform: rotateX(23deg) rotateY(-13deg) rotateZ(9deg) scale(var(--s, 1.14));
		translate: var(--dx, 0px) 0;
		transition: transform 0.7s cubic-bezier(0.2, 0.8, 0.2, 1);
		font-family: Inter, sans-serif;
		color: #ededed;
	}
	.plane :global(.layer) {
		position: absolute;
		box-sizing: border-box;
		transform-style: preserve-3d;
		transform: translateZ(var(--z, 0px));
		transition: transform 0.7s cubic-bezier(0.2, 0.8, 0.2, 1);
		/* dark halo so small gray labels stay legible over the glow */
		text-shadow: 0 1px 6px rgba(0, 0, 0, 0.9);
	}
	.l0 {
		inset: 0;
		background: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='4' height='4'%3E%3Crect width='1.2' height='1.2' fill='white' fill-opacity='0.055'/%3E%3C/svg%3E") 0 0 / 4px 4px #0c0c0c;
		border: 1px solid #262626;
		border-radius: 16px;
		/* kept light: large dark shadows band visibly on the near-black page */
		box-shadow: 0 40px 80px rgba(0, 0, 0, 0.4);
	}
	/* on the glow: drop shadow + ambient shadow keep text that overhangs the edge readable */
	.l0.ambient {
		box-shadow:
			0 60px 120px rgba(0, 0, 0, 0.7),
			0 0 80px 24px rgba(0, 0, 0, 0.6);
	}

	/* ── material ── */
	.plane :global(.layer > i) {
		position: absolute;
		pointer-events: none;
		display: block;
	}
	/* contact shadow: JS moves/scales it with the lift (transform only, no repaint) */
	.plane :global(.drop) {
		inset: 0;
		border-radius: inherit;
		transform: translateZ(-1px);
		box-shadow: 0 10px 24px rgba(0, 0, 0, 0.42);
		transition: transform 0.7s cubic-bezier(0.2, 0.8, 0.2, 1);
	}
	.plane :global(.layer.own-shadow) {
		box-shadow: 0 10px 24px rgba(0, 0, 0, 0.42);
	}
	/* back plate at the depth of the edge faces: closes the rounded corners, where the
	   straight faces stop (normally the .drop behind the layer covers them) */
	.plane :global(.back) {
		inset: 0;
		border-radius: inherit;
		transform: translateZ(-5px);
		background: #101010;
	}
	/* edge faces: 5px of thickness behind the front surface; back-facing ones are culled */
	.plane :global(.face) {
		--d: 5px;
		background: #1d1d1d;
		backface-visibility: hidden;
	}
	.plane :global(.face.top) {
		left: var(--r);
		right: var(--r);
		top: 0;
		height: var(--d);
		transform-origin: top;
		transform: rotateX(-90deg);
		background: #2c2c2c;
	}
	.plane :global(.face.bottom) {
		left: var(--r);
		right: var(--r);
		bottom: 0;
		height: var(--d);
		transform-origin: bottom;
		transform: rotateX(90deg);
		background: #101010;
	}
	.plane :global(.face.left) {
		top: var(--r);
		bottom: var(--r);
		left: 0;
		width: var(--d);
		transform-origin: left;
		transform: rotateY(90deg);
		background: #1f1f1f;
	}
	.plane :global(.face.right) {
		top: var(--r);
		bottom: var(--r);
		right: 0;
		width: var(--d);
		transform-origin: right;
		transform: rotateY(-90deg);
		background: #181818;
	}
	/* static matte base: faint square-dot texture (4px grid) + a soft diagonal sheen */
	.plane :global(.sheen) {
		inset: 0;
		border-radius: inherit;
		background:
			url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='4' height='4'%3E%3Crect width='1.2' height='1.2' fill='white' fill-opacity='0.055'/%3E%3C/svg%3E") 0 0 / 4px 4px,
			radial-gradient(circle at 30% 0%, rgba(255, 255, 255, 0.015) 0, transparent 38%),
			linear-gradient(135deg, rgba(255, 255, 255, 0.018), transparent 30%);
	}
	/* cursor glare: only its opacity (= lift) animates, the gradient position is set per frame */
	.plane :global(.glare) {
		inset: 0;
		border-radius: inherit;
		opacity: 0.35;
		transition: opacity 0.7s cubic-bezier(0.2, 0.8, 0.2, 1);
		background:
			radial-gradient(circle at var(--gx, 30%) var(--gy, 0%), rgba(255, 255, 255, 0.065) 0, transparent 36%),
			radial-gradient(ellipse 20% 12% at var(--gx, 30%) var(--gy, 0%), rgba(255, 255, 255, 0.035) 0, transparent 100%);
	}
	/* specular rim: only the 1px border lights up, on the side facing the cursor */
	.plane :global(.rim) {
		inset: -1px;
		border-radius: inherit;
		padding: 1px;
		opacity: 0.2;
		transition: opacity 0.7s cubic-bezier(0.2, 0.8, 0.2, 1);
		background: radial-gradient(circle at var(--gx, 30%) var(--gy, 0%), rgba(255, 255, 255, 0.3) 0, transparent 30%);
		mask:
			linear-gradient(#000 0 0) content-box,
			linear-gradient(#000 0 0);
		mask-composite: exclude;
	}

	.plane.mirror {
		transform: rotateX(23deg) rotateY(13deg) rotateZ(-9deg) scale(var(--s, 1.14));
	}
	@media (max-width: 820px) {
		.stage {
			height: var(--fit-h, 380px);
		}
		.plane {
			transform: rotateX(23deg) rotateY(-13deg) rotateZ(9deg) scale(var(--s, 0.55));
		}
		.plane.mirror {
			transform: rotateX(23deg) rotateY(13deg) rotateZ(-9deg) scale(var(--s, 0.55));
		}
	}
	@media (prefers-reduced-motion: reduce) {
		.plane,
		.plane :global(.layer),
		.plane :global(.drop),
		.plane :global(.glare),
		.plane :global(.rim) {
			transition: none;
		}
	}
</style>
