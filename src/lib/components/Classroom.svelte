<script lang="ts">
	import { getCopy } from '$lib/i18n';
	const c = getCopy();
</script>

<section id="unterricht" class="border-y border-(--divider) bg-(--bg-band)">
	<div class="container flex flex-col gap-10 py-[88px]">
		<h2 class="m-0 font-serif text-[44px] font-medium tracking-[-1px]">{c.classroom.title}</h2>
		<div class="grid grid-cols-3 gap-5 max-[820px]:grid-cols-1">
			{#each c.classroom.steps as s}
				<div class="flex flex-col gap-3 border-t-2 border-[#2a2a2a] pt-5">
					<h4 class="m-0 text-[22px] font-semibold">{s.title}</h4>
					<p class="m-0 leading-[1.55] text-(--muted)">{s.text}</p>
				</div>
			{/each}
		</div>
	</div>
</section>
