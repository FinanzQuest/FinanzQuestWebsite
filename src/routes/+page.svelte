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

	const description =
		'FinanzQuest ist eine Web-App für den Wirtschaftsunterricht. Schüler:innen lernen Zinseszins, ETFs und Diversifikation und legen dann mit Spielgeld zu echten Kursen an.';
	const title = 'FinanzQuest – Finanzbildung für den Unterricht';
</script>

<svelte:head>
	<title>{title}</title>
	<meta name="description" content={description} />
	<meta property="og:type" content="website" />
	<meta property="og:title" content={title} />
	<meta property="og:description" content={description} />
	<meta property="og:locale" content="de_DE" />
	<!-- [TODO: OG image, add <meta property="og:image"> once an image exists] -->
</svelte:head>

<div class="relative min-h-screen overflow-x-clip bg-(--bg) font-sans text-(--text)">
	<Header />
	<main>
		<Hero />
		<Stats />
		<Problem />
		<AppSection />
		<Classroom />
		<Trust />
		<FinalCta />
	</main>
	<Footer />
</div>
