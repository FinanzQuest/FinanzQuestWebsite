<script lang="ts">
	import type { Snippet } from 'svelte';

	// `z` = resting translateZ in px; hover lifts it to z * (1 + lift), so the default
	// lift of 1 doubles it. `class`/`style` position the layer.
	let {
		z,
		lift = 1,
		style = '',
		class: className = '',
		children
	}: { z: number; lift?: number; style?: string; class?: string; children?: Snippet } = $props();
</script>

<div class="layer {className}" style="--z:{z}px;{style}" data-lift={lift} aria-hidden="true">
	{@render children?.()}
</div>
