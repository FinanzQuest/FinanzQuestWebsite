<script lang="ts">
	import { getCopy } from '$lib/i18n';
	const c = getCopy();
	const jufoUrl =
		'https://www.jugend-forscht.de/index.php?id=262&tx_smsjufoprojects_smsjufprojectdb%5Bproject%5D=7780&tx_smsjufoprojects_smsjufprojectdb%5Baction%5D=show&tx_smsjufoprojects_smsjufprojectdb%5Bcontroller%5D=Project&cHash=452e22169d89b5f66b70b48fa36451e2';
	const pills: { label: string; href?: string }[] = [
		{ label: c.trust.openSource },
		{ label: c.trust.ownServer },
		{ label: c.trust.nonProfit },
		{ label: c.trust.jufo, href: jufoUrl }
	];
</script>

<section class="container flex flex-wrap gap-4 py-[72px]">
	{#each pills as p}
		{#if p.href}
			<a href={p.href} target="_blank" rel="noopener noreferrer" class="rounded-full border border-(--border) px-5 py-3 text-[15px] text-[#d0d0d0] no-underline transition-colors hover:border-(--accent) hover:text-(--text) focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-(--accent)">{p.label}</a>
		{:else}
			<span class="rounded-full border border-(--border) px-5 py-3 text-[15px] text-[#d0d0d0]">{p.label}</span>
		{/if}
	{/each}
</section>
