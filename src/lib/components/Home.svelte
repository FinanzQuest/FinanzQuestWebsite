<script lang="ts">
	import Header from '$lib/components/Header.svelte';
	import Hero from '$lib/components/Hero.svelte';
	import Stats from '$lib/components/Stats.svelte';
	import Problem from '$lib/components/Problem.svelte';
	import AppSection from '$lib/components/AppSection.svelte';
	import Classroom from '$lib/components/Classroom.svelte';
	import Trust from '$lib/components/Trust.svelte';
	import FinalCta from '$lib/components/FinalCta.svelte';
	import Footer from '$lib/components/Footer.svelte';
	import NoiseBackground from '$lib/components/NoiseBackground.svelte';
	import { copy, setCopy, type Locale } from '$lib/i18n';

	let { locale }: { locale: Locale } = $props();

	// set once per page; the locale never changes while a page is mounted
	// svelte-ignore state_referenced_locally
	const c = copy[locale];
	setCopy(c);
</script>

<svelte:head>
	<title>{c.meta.title}</title>
	<meta name="description" content={c.meta.description} />
	<link rel="canonical" href="https://finanzquest.app{c.path}" />
	<link rel="alternate" hreflang="de" href="https://finanzquest.app/" />
	<link rel="alternate" hreflang="en" href="https://finanzquest.app/en/" />
	<link rel="alternate" hreflang="x-default" href="https://finanzquest.app/" />
	<meta property="og:type" content="website" />
	<meta property="og:title" content={c.meta.title} />
	<meta property="og:description" content={c.meta.description} />
	<meta property="og:locale" content={c.ogLocale} />
	<meta property="og:url" content="https://finanzquest.app{c.path}" />
	<meta property="og:image" content="https://finanzquest.app/og.jpg" />
	<meta property="og:image:width" content="1200" />
	<meta property="og:image:height" content="630" />
	<meta property="og:image:alt" content={c.meta.ogImageAlt} />
	<meta name="twitter:card" content="summary_large_image" />
</svelte:head>

<div class="relative min-h-screen overflow-x-clip font-sans text-(--text)">
	<!-- subtle dark fade at the top so the nav stays readable over the glow -->
	<div aria-hidden="true" class="pointer-events-none absolute inset-x-0 top-0 -z-10 h-48 bg-linear-to-b from-(--bg)/75 via-(--bg)/35 to-transparent"></div>
	<Header />
	<main>
		<Hero />
		<!-- solid from here on: the background only shows behind the hero and through the CTA box -->
		<div class="bg-(--bg)">
			<Stats />
			<!-- light from above, behind the problem cards and down through the showcases -->
			<div class="relative isolate">
				<NoiseBackground vertical dim class="absolute inset-0 -z-10" />
				<Problem />
				<AppSection />
			</div>
			<Classroom />
			<Trust />
		</div>
		<FinalCta />
	</main>
	<Footer />
</div>
