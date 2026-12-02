<script lang="ts">
	import './layout.css';
	import NoiseBackground from '$lib/components/NoiseBackground.svelte';

	let { children } = $props();
</script>

<svelte:head><link rel="icon" href="/favicon.svg" type="image/svg+xml" /></svelte:head>
<!-- fixed behind every page, stays in place while scrolling -->
<NoiseBackground class="fixed inset-0 -z-10" />
{@render children()}
