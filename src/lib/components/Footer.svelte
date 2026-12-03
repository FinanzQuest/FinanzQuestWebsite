<script lang="ts">
	import { getCopy } from '$lib/i18n';
	const c = getCopy();
</script>

<footer class="border-t border-(--divider) bg-(--bg)">
	<div class="container flex flex-wrap justify-between gap-4 py-7 text-sm text-(--secondary)">
		<span>{c.footer.credit}</span>
		<span>
			<a href="/impressum/" hreflang={c.footer.legalLang} class="text-(--secondary) no-underline hover:text-(--text)">{c.footer.imprint}</a>
			·
			<a href="/datenschutz/" hreflang={c.footer.legalLang} class="text-(--secondary) no-underline hover:text-(--text)">{c.footer.privacy}</a>
		</span>
	</div>
</footer>
