<script lang="ts">
	import { getCopy } from '$lib/i18n';
	const c = getCopy();
</script>

<section class="container flex flex-col gap-10 pt-24 pb-10">
	<h2 class="m-0 max-w-[760px] font-serif text-[44px] font-medium tracking-[-1px]">{c.problem.title}</h2>
	<div class="grid grid-cols-3 gap-5 max-[820px]:grid-cols-1">
		<div class="flex flex-col gap-3 rounded-[14px] border border-[#222] bg-(--card)/80 p-7">
			<span class="font-display text-4xl leading-none font-bold tracking-[-1px]">{c.problem.surveyA} <span class="text-xl text-(--secondary)">{c.problem.surveyVs}</span> {c.problem.surveyB}</span>
			<p class="m-0 leading-[1.55] text-(--muted)">
				{c.problem.surveyText}
				<span class="text-[#777]">{c.problem.surveySource}</span>
			</p>
		</div>
		<div class="flex flex-col gap-3 rounded-[14px] border border-[#222] bg-(--card)/80 p-7">
			<span class="font-display text-4xl leading-none font-bold tracking-[-1px]">{c.problem.gradeValue}</span>
			<p class="m-0 leading-[1.55] text-(--muted)">{c.problem.gradeText}</p>
		</div>
		<div class="flex flex-col gap-3 rounded-[14px] border border-[#222] bg-(--card)/80 p-7">
			<span class="font-display text-4xl leading-none font-bold tracking-[-1px]">{c.problem.fundingValue}</span>
			<p class="m-0 leading-[1.55] text-(--muted)">{c.problem.fundingText}</p>
		</div>
	</div>
</section>
