<script lang="ts">
	import Logo from './Logo.svelte';
</script>

<header class="container flex flex-wrap items-center justify-between gap-4 py-6">
	<a href="#top" class="flex items-center gap-2.5 text-(--text) no-underline hover:text-(--text)">
		<Logo size={30} />
		<span class="font-serif text-[26px] tracking-[-0.5px]">finanzquest</span>
	</a>
	<nav class="flex flex-wrap items-center gap-7 text-[15px]" aria-label="Hauptnavigation">
		<a href="#zahlen" class="text-(--muted) no-underline hover:text-(--text)">Ergebnisse</a>
		<a href="#app" class="text-(--muted) no-underline hover:text-(--text)">Die App</a>
		<a href="#unterricht" class="text-(--muted) no-underline hover:text-(--text)">Für Lehrkräfte</a>
		<a
			href="https://finanzquest.app/try"
			class="rounded-full bg-(--text) max-[820px]:hidden px-[18px] py-2.5 font-semibold text-(--bg) no-underline hover:bg-white hover:text-(--bg)"
			>Ausprobieren</a
		>
	</nav>
</header>
