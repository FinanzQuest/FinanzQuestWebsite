<svelte:head>
	<title>Impressum – FinanzQuest</title>
	<meta name="robots" content="noindex" />
</svelte:head>

<main class="container py-24 text-(--text)">
	<a href="/" class="text-sm">← Zurück</a>
	<h1 class="mt-8 font-serif text-5xl font-medium">Impressum</h1>

	<div class="legal mt-10 max-w-[68ch]">
		<h2>Angaben gemäß § 5 DDG</h2>
		<p>
			Johannes Till Schmidt<br />
			Lerchenfeldstraße 21<br />
			80538 München
		</p>

		<h2>Kontakt</h2>
		<p>
			Telefon: <a href="tel:+491776858496">+49 177 6858496</a><br />
			E-Mail: <a href="mailto:kontakt@finanzquest.app">kontakt@finanzquest.app</a>
		</p>

		<h2>Verbraucherstreitbeilegung</h2>
		<p>
			Wir sind nicht bereit und nicht verpflichtet, an Streitbeilegungsverfahren vor einer
			Verbraucherschlichtungsstelle teilzunehmen.
		</p>
	</div>
</main>

<style>
	.legal h2 {
		margin-top: 2.5rem;
		font-family: var(--font-serif);
		font-size: 1.5rem;
		font-weight: 500;
	}
	.legal p {
		margin-top: 0.75rem;
		color: var(--muted);
		line-height: 1.7;
	}
	.legal a {
		color: var(--text);
		text-decoration: underline;
		text-underline-offset: 3px;
	}
</style>
