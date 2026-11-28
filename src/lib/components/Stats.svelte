<script lang="ts">
	const stats = [
		{ value: '38', label: 'Schüler:innen im ersten Pilotdurchlauf' },
		{ value: '+122 %', label: 'Wissenszuwachs in einer Unterrichtseinheit (Klasse 11)', green: true },
		{ value: '63 %', label: 'interessieren sich danach mehr für ihre finanzielle Zukunft' },
		{ value: '4,25', unit: ' / 5', label: 'Weiterempfehlung durch die Schüler:innen' }
	];
</script>

<section id="zahlen" class="border-y border-(--divider) bg-(--bg-band)">
	<div class="container flex flex-col gap-9 py-16">
		<div class="flex flex-wrap items-end justify-between gap-6">
			<h2 class="m-0 max-w-[560px] font-serif text-4xl font-medium tracking-[-0.5px]">
				An meiner Schule getestet und mit Pre- und Post-Test gemessen.
			</h2>
			<p class="m-0 font-mono text-[13px] text-(--secondary)">Pilot · Mai 2026 · Klassen 9 &amp; 11</p>
		</div>
		<div class="grid grid-cols-4 gap-px overflow-hidden rounded-[14px] border border-(--divider) bg-(--divider) max-[820px]:grid-cols-2">
			{#each stats as s}
				<div class="flex flex-col gap-2.5 bg-(--bg-band) p-7 max-[820px]:p-5">
					<span class="font-mono text-[52px] font-bold tracking-[-2px] max-[820px]:text-[28px] max-[820px]:tracking-[-1px] {s.green ? 'text-(--accent)' : ''}">
						{s.value}{#if s.unit}<span class="text-2xl text-(--secondary) max-[820px]:text-base">{s.unit}</span>{/if}
					</span>
					<span class="text-[15px] text-(--muted)">{s.label}</span>
				</div>
			{/each}
		</div>
		<div class="flex flex-wrap items-center gap-5 font-mono text-[15px]">
			<span class="text-(--secondary)">Richtige Antworten, Klasse 11</span>
			<span class="flex items-center gap-3 whitespace-nowrap max-[820px]:gap-2 max-[820px]:text-[13px]">
				<span>vorher 38 %</span>
				<span class="block h-1.5 w-[120px] rounded-[3px] max-[820px]:w-14" style="background:linear-gradient(90deg,#3a3a3a 0 46%,#40d978 46% 100%)"></span>
				<span class="text-(--accent)">nachher 83 %</span>
			</span>
		</div>
	</div>
</section>
