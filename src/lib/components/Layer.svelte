<script lang="ts">
	import type { Snippet } from 'svelte';

	// `z` = resting translateZ in px; hover lifts to double. `class`/`style` position the layer.
	let {
		z,
		style = '',
		class: className = '',
		children
	}: { z: number; style?: string; class?: string; children?: Snippet } = $props();
</script>

<div class="layer {className}" style="--z:{z}px;{style}" aria-hidden="true">
	{@render children?.()}
</div>
