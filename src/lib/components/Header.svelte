<script lang="ts">
	import { getCopy } from '$lib/i18n';
	const c = getCopy();
</script>

<header class="container flex flex-wrap items-center justify-between gap-4 py-6">
	<a href="#top" class="flex items-center no-underline">
		<img src="/logo_full.svg" alt="FinanzQuest" height="30" width="177" class="h-[30px] w-auto" />
	</a>
	<nav class="flex flex-wrap items-center gap-7 text-[15px]" aria-label={c.header.navLabel}>
		<a href="#zahlen" class="text-(--muted) no-underline hover:text-(--text)">{c.header.results}</a>
		<a href="#app" class="text-(--muted) no-underline hover:text-(--text)">{c.header.app}</a>
		<a href="#unterricht" class="text-(--muted) no-underline hover:text-(--text)">{c.header.teachers}</a>
		<a
			href={c.header.switchHref}
			hreflang={c.header.switchLang}
			lang={c.header.switchLang}
			aria-label={c.header.switchLabel}
			class="text-sm text-(--muted) no-underline hover:text-(--text) focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-(--accent)"
			>{c.header.switchShort}</a
		>
		<a
			href={__TRY_URL__}
			class="rounded-full bg-(--text) max-[820px]:hidden px-[18px] py-2.5 font-semibold text-(--bg) no-underline hover:bg-white hover:text-(--bg)"
			>{c.header.cta}</a
		>
	</nav>
</header>
