<script lang="ts">
	// pre/post test, Klasse 11: share of correct answers, drawn on the same 0–100 % scale
	const test = [
		{ label: 'vorher', value: 38 },
		{ label: 'nachher', value: 83, green: true }
	];
	// 4,25 of 5: four full segments and a quarter of the fifth
	const rating = 4.25;
	const segments = [0, 1, 2, 3, 4].map((i) => Math.min(Math.max(rating - i, 0), 1));

	const tile = 'flex rounded-[14px] border border-(--divider) bg-(--card) p-6 max-[820px]:p-4';
	const display = 'font-display leading-none font-bold';
	const value = `${display} text-[40px] tracking-[-1.5px] max-[820px]:text-[28px] max-[820px]:tracking-[-1px]`;
	const label = 'text-[15px] text-(--muted)';
</script>

<section id="zahlen" class="border-y border-(--divider) bg-(--bg-band)">
	<div class="container flex flex-col gap-9 py-16">
		<div class="flex flex-wrap items-end justify-between gap-6">
			<h2 class="m-0 max-w-[560px] font-serif text-4xl font-medium tracking-[-0.5px]">
				An meiner Schule getestet und mit Pre- und Post-Test gemessen.
			</h2>
			<p class="m-0 font-sans text-[13px] text-(--secondary)">Pilot · Mai 2026 · Klassen 9 &amp; 11</p>
		</div>

		<div class="grid grid-cols-4 gap-3 max-[820px]:grid-cols-2">
			<!-- lead tile: knowledge gain with the before/after chart -->
			<div class="{tile} col-span-2 row-span-2 flex-col justify-between gap-6">
				<div class="flex flex-col gap-2.5">
					<span class="{display} text-[56px] tracking-[-2px] text-(--accent) max-[820px]:text-[36px] max-[820px]:tracking-[-1px]">+122 %</span>
					<span class={label}>Wissenszuwachs in einer Unterrichtseinheit (Klasse 11)</span>
				</div>
				<div class="flex flex-col gap-3">
					<span class="text-[13px] text-(--secondary)">Richtige Antworten, Klasse 11</span>
					{#each test as t}
						<div class="grid grid-cols-[64px_1fr_44px] items-center gap-3 text-[15px] max-[820px]:grid-cols-[56px_1fr_40px] max-[820px]:text-[13px]">
							<span class={t.green ? 'text-(--accent)' : 'text-(--muted)'}>{t.label}</span>
							<span class="block h-2 overflow-hidden rounded-full bg-(--divider)">
								<span
									class="block h-full rounded-full {t.green ? 'bg-(--accent)' : 'bg-[#3a3a3a]'}"
									style:width="{t.value}%"
								></span>
							</span>
							<span class="text-right tabular-nums {t.green ? 'text-(--accent)' : 'text-(--text)'}">{t.value} %</span>
						</div>
					{/each}
				</div>
			</div>

			<div class="{tile} flex-col gap-2.5">
				<span class={value}>38</span>
				<span class={label}>Schüler:innen im ersten Pilotdurchlauf</span>
			</div>

			<div class="{tile} flex-col gap-2.5">
				<span class={value}>63 %</span>
				<span class={label}>interessieren sich danach mehr für ihre finanzielle Zukunft</span>
			</div>

			<div class="{tile} col-span-2 flex-row flex-wrap items-end justify-between gap-6">
				<div class="flex flex-col gap-2.5">
					<span class={value}>4,25<span class="text-xl text-(--secondary) max-[820px]:text-base"> / 5</span></span>
					<span class={label}>Weiterempfehlung durch die Schüler:innen</span>
				</div>
				<div class="flex gap-1.5 pb-1" aria-hidden="true">
					{#each segments as fill}
						<span class="block h-2 w-10 overflow-hidden rounded-full bg-(--divider) max-[820px]:w-7">
							<span class="block h-full bg-(--text)" style:width="{fill * 100}%"></span>
						</span>
					{/each}
				</div>
			</div>
		</div>
	</div>
</section>
