<script lang="ts">
	import DepotShowcase from './showcases/DepotShowcase.svelte';
</script>

<section id="top" class="container grid grid-cols-[minmax(0,4.5fr)_minmax(0,7.5fr)] items-center gap-16 pt-[72px] pb-14 max-[820px]:grid-cols-1 max-[820px]:gap-4 max-[820px]:pt-8">
	<div class="flex flex-col gap-7">
		<a href="https://www.jugend-forscht.de/index.php?id=262&amp;tx_smsjufoprojects_smsjufprojectdb%5Bproject%5D=7780&amp;tx_smsjufoprojects_smsjufprojectdb%5Baction%5D=show&amp;tx_smsjufoprojects_smsjufprojectdb%5Bcontroller%5D=Project&amp;cHash=452e22169d89b5f66b70b48fa36451e2" target="_blank" rel="noopener noreferrer" class="inline-flex items-center self-start rounded-full border border-(--accent) bg-(--accent)/15 px-4 py-2 text-sm font-medium text-white no-underline hover:text-white focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-(--accent)">
			Bundeswettbewerb Jugend forscht 2026
		</a>
		<h1 class="m-0 font-serif text-[72px] leading-none font-medium tracking-[-1.5px] max-[820px]:text-[44px]">
			Investieren lernen, bevor es ernst wird.
		</h1>
		<p class="m-0 max-w-[460px] text-[19px] leading-[1.55] text-(--muted)">
			FinanzQuest ist eine Web-App für den Wirtschaftsunterricht. Schüler:innen lernen Zinseszins, ETFs und Diversifikation und legen dann mit Spielgeld zu echten Kursen an.
		</p>
		<div class="flex flex-wrap items-center gap-3.5">
			<a
				href={__TRY_URL__}
				class="inline-flex items-center gap-2.5 rounded-xl bg-(--accent) px-[30px] py-[18px] text-lg font-bold text-(--on-accent) no-underline hover:bg-(--accent-hover) hover:text-(--on-accent)"
			>
				Jetzt ausprobieren
				<svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" aria-hidden="true"><path d="M5 12h14M13 6l6 6-6 6" /></svg>
			</a>
			<span class="text-sm text-(--secondary)">Kostenlos und Open Source</span>
		</div>
	</div>
	<DepotShowcase />
</section>
