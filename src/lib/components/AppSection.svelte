<script lang="ts">
	import LernpfadShowcase from './showcases/LernpfadShowcase.svelte';
	import WertpapierShowcase from './showcases/WertpapierShowcase.svelte';
</script>

<section id="app" class="container flex flex-col gap-[72px] py-20">
	<div class="grid grid-cols-[minmax(0,4.5fr)_minmax(0,7.5fr)] items-center gap-16 max-[820px]:grid-cols-1">
		<div class="flex flex-col gap-[18px]">
			<span class="font-mono text-[13px] text-(--accent)">Lernpfad</span>
			<h3 class="m-0 font-serif text-4xl font-medium tracking-[-0.5px]">Vom Zinseszins bis zur Anlegerpsychologie.</h3>
			<p class="m-0 text-[17px] leading-[1.6] text-(--muted)">
				Die Lektionen führen von „Warum vorsorgen?“ über Rendite &amp; Zinseszins und Risiko &amp; Streuung bis zu ETFs &amp; Sparplan; danach kommen Vertiefungen zu Aktien, Anleihen und Anlegerpsychologie. Dazu gibt es XP, Streaks und Checkpoint-Quiz.
			</p>
		</div>
		<LernpfadShowcase />
	</div>
	<div class="grid grid-cols-[minmax(0,7.5fr)_minmax(0,4.5fr)] items-center gap-16 max-[820px]:grid-cols-1">
		<div class="max-[820px]:order-2"><WertpapierShowcase /></div>
		<div class="flex flex-col gap-[18px] max-[820px]:order-1">
			<span class="font-mono text-[13px] text-(--accent)">Depot-Simulation</span>
			<h3 class="m-0 font-serif text-4xl font-medium tracking-[-0.5px]">Spielgeld zu echten Kursen, angelegt auf lange Sicht.</h3>
			<p class="m-0 text-[17px] leading-[1.6] text-(--muted)">
				Über 1.000 Aktien, ETFs, Anleihen und Rohstoffe mit tagesaktuellen Kursen. Schüler:innen bauen ein eigenes Depot auf, richten Sparpläne ein und vergleichen sich im Leaderboard.
			</p>
		</div>
	</div>
</section>
