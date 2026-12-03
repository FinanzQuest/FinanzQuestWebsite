<script lang="ts">
	import { getCopy } from '$lib/i18n';
	const c = getCopy();
	import LernpfadShowcase from './showcases/LernpfadShowcase.svelte';
	import WertpapierShowcase from './showcases/WertpapierShowcase.svelte';
</script>

<section id="app" class="container flex flex-col gap-[72px] py-20">
	<div class="grid grid-cols-[minmax(0,4.5fr)_minmax(0,7.5fr)] items-center gap-16 max-[820px]:grid-cols-1">
		<div class="flex flex-col gap-[18px]">
			<span class="font-sans text-[13px] text-(--accent)">{c.app.pathLabel}</span>
			<h3 class="m-0 font-serif text-4xl font-medium tracking-[-0.5px]">{c.app.pathTitle}</h3>
			<p class="m-0 text-[17px] leading-[1.6] text-(--muted)">
				{c.app.pathText}
			</p>
		</div>
		<LernpfadShowcase />
	</div>
	<div class="grid grid-cols-[minmax(0,7.5fr)_minmax(0,4.5fr)] items-center gap-16 max-[820px]:grid-cols-1">
		<div class="max-[820px]:order-2"><WertpapierShowcase /></div>
		<div class="flex flex-col gap-[18px] max-[820px]:order-1">
			<span class="font-sans text-[13px] text-(--accent)">{c.app.depotLabel}</span>
			<h3 class="m-0 font-serif text-4xl font-medium tracking-[-0.5px]">{c.app.depotTitle}</h3>
			<p class="m-0 text-[17px] leading-[1.6] text-(--muted)">
				{c.app.depotText}
			</p>
		</div>
	</div>
</section>
