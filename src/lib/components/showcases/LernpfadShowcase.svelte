<script lang="ts">
	import LayerStage from '../LayerStage.svelte';
	import Layer from '../Layer.svelte';
	import { getCopy } from '$lib/i18n';
	const c = getCopy();
</script>

<LayerStage label={c.showcases.path} height={520}>
<Layer z={20} style="left:38px;top:8px;width:544px" class="head">
	<div>
		<div class="h1">Lernpfad</div>
		<div class="sub">Schritt für Schritt zum sicheren Anleger.</div>
	</div>
	<div class="chips">
		<span class="chip"><span class="spark"><svg width="9" height="9" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" ><path d="M11.017 2.814a1 1 0 0 1 1.966 0l1.051 5.558a2 2 0 0 0 1.594 1.594l5.558 1.051a1 1 0 0 1 0 1.966l-5.558 1.051a2 2 0 0 0-1.594 1.594l-1.051 5.558a1 1 0 0 1-1.966 0l-1.051-5.558a2 2 0 0 0-1.594-1.594l-5.558-1.051a1 1 0 0 1 0-1.966l5.558-1.051a2 2 0 0 0 1.594-1.594z"/><path d="M20 2v4"/><path d="M22 4h-4"/><circle cx="4" cy="20" r="2"/></svg></span>0 XP</span>
		<span class="chip"><span class="flame"><svg width="9" height="9" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" ><path d="M12 3q1 4 4 6.5t3 5.5a1 1 0 0 1-14 0 5 5 0 0 1 1-3 1 1 0 0 0 5 0c0-2-1.5-3-1.5-5q0-2 2.5-4"/></svg></span>0</span>
	</div>
</Layer>
<Layer z={30} style="left:178px;top:36px;width:264px;height:56px" class="card main">
	<span class="ibox"><svg width="9" height="9" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" ><path d="M14 9.536V7a4 4 0 0 1 4-4h1.5a.5.5 0 0 1 .5.5V5a4 4 0 0 1-4 4 4 4 0 0 0-4 4c0 2 1 3 1 5a5 5 0 0 1-1 3"/><path d="M4 9a5 5 0 0 1 8 4 5 5 0 0 1-8-4"/><path d="M5 21h14"/></svg></span>
	<span class="col">
		<span class="ttl">Grundlagen</span>
		<span class="desc">Warum Vorsorge, Zinseszins und der Weg zum ersten ETF.</span>
		<span class="tag">PFLICHT FÜR ETFS</span>
	</span>
</Layer>
<Layer z={10} style="left:310px;top:326px;width:1px;height:16px" class="line"></Layer>
<Layer z={85} style="left:260px;top:114px" class="node active">
	<span class="wrap"><span class="halo"></span><span class="disc" style="width:28px;height:28px"><svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" ><path d="M12 7v14"/><path d="M3 18a1 1 0 0 1-1-1V4a1 1 0 0 1 1-1h5a4 4 0 0 1 4 4 4 4 0 0 1 4-4h5a1 1 0 0 1 1 1v13a1 1 0 0 1-1 1h-6a3 3 0 0 0-3 3 3 3 0 0 0-3-3z"/></svg></span></span>
	<span class="nlabel">Warum vorsorgen?</span>
</Layer>
<Layer z={70} style="left:278px;top:157px" class="node locked">
	<span class="wrap"><span class="disc" style="width:28px;height:28px"><svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" ><rect width="18" height="11" x="3" y="11" rx="2" ry="2"/><path d="M7 11V7a5 5 0 0 1 10 0v4"/></svg></span></span>
	<span class="nlabel">Rendite &amp; Zinseszins</span>
</Layer>
<Layer z={55} style="left:288px;top:198px" class="node locked">
	<span class="wrap"><span class="disc" style="width:28px;height:28px"><svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" ><rect width="18" height="11" x="3" y="11" rx="2" ry="2"/><path d="M7 11V7a5 5 0 0 1 10 0v4"/></svg></span></span>
	<span class="nlabel">Risiko &amp; Streuung</span>
</Layer>
<Layer z={42} style="left:278px;top:238px" class="node locked">
	<span class="wrap"><span class="disc" style="width:28px;height:28px"><svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" ><rect width="18" height="11" x="3" y="11" rx="2" ry="2"/><path d="M7 11V7a5 5 0 0 1 10 0v4"/></svg></span></span>
	<span class="nlabel">ETFs &amp; Sparplan</span>
</Layer>
<Layer z={30} style="left:260px;top:278px" class="node locked cp">
	<span class="wrap"><span class="disc" style="width:32px;height:32px"><svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" ><path d="M10 14.66v1.626a2 2 0 0 1-.976 1.696A5 5 0 0 0 7 21.978"/><path d="M14 14.66v1.626a2 2 0 0 0 .976 1.696A5 5 0 0 1 17 21.978"/><path d="M18 9h1.5a1 1 0 0 0 0-5H18"/><path d="M4 22h16"/><path d="M6 9a6 6 0 0 0 12 0V3a1 1 0 0 0-1-1H7a1 1 0 0 0-1 1z"/><path d="M6 9H4.5a1 1 0 0 1 0-5H6"/></svg></span></span>
	<span class="nlabel">Checkpoint Grundlagen</span>
</Layer>
<Layer z={20} style="left:38px;top:346px;width:124px;height:86px" class="card mod">
	<span class="ibox"><svg width="8" height="8" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" ><path d="M16 7h6v6"/><path d="m22 7-8.5 8.5-5-5L2 17"/></svg></span>
	<span class="col">
		<span class="ttl">Aktien</span>
		<span class="desc">Unternehmen bewerten und Kennzahlen richtig lesen.</span>
		<span class="tag">PFLICHT FÜR AKTIEN</span>
		<span class="lockrow"><svg width="6" height="6" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" ><rect width="18" height="11" x="3" y="11" rx="2" ry="2"/><path d="M7 11V7a5 5 0 0 1 10 0v4"/></svg><span>Schließe zuerst den vorherigen Pfad ab</span></span>
	</span>
</Layer>
<Layer z={30} style="left:178px;top:346px;width:124px;height:86px" class="card mod">
	<span class="ibox"><svg width="8" height="8" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" ><path d="M21 12c.552 0 1.005-.449.95-.998a10 10 0 0 0-8.953-8.951c-.55-.055-.998.398-.998.95v8a1 1 0 0 0 1 1z"/><path d="M21.21 15.89A10 10 0 1 1 8 2.83"/></svg></span>
	<span class="col">
		<span class="ttl">ETFs</span>
		<span class="desc">Indizes, Länder, Sektoren und Kosten im Vergleich.</span>
		<span class="tag">OPTIONAL</span>
		<span class="lockrow"><svg width="6" height="6" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" ><rect width="18" height="11" x="3" y="11" rx="2" ry="2"/><path d="M7 11V7a5 5 0 0 1 10 0v4"/></svg><span>Schließe zuerst den vorherigen Pfad ab</span></span>
	</span>
</Layer>
<Layer z={42} style="left:318px;top:346px;width:124px;height:86px" class="card mod">
	<span class="ibox"><svg width="8" height="8" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" ><path d="M12 18V5"/><path d="M15 13a4.17 4.17 0 0 1-3-4 4.17 4.17 0 0 1-3 4"/><path d="M17.598 6.5A3 3 0 1 0 12 5a3 3 0 1 0-5.598 1.5"/><path d="M17.997 5.125a4 4 0 0 1 2.526 5.77"/><path d="M18 18a4 4 0 0 0 2-7.464"/><path d="M19.967 17.483A4 4 0 1 1 12 18a4 4 0 1 1-7.967-.517"/><path d="M6 18a4 4 0 0 1-2-7.464"/><path d="M6.003 5.125a4 4 0 0 0-2.526 5.77"/></svg></span>
	<span class="col">
		<span class="ttl">Psychologie</span>
		<span class="desc">Kopf behalten bei Crashs, Timing und Rebalancing.</span>
		<span class="lockrow"><svg width="6" height="6" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" ><rect width="18" height="11" x="3" y="11" rx="2" ry="2"/><path d="M7 11V7a5 5 0 0 1 10 0v4"/></svg><span>Schließe zuerst den vorherigen Pfad ab</span></span>
	</span>
</Layer>
<Layer z={55} style="left:458px;top:346px;width:124px;height:86px" class="card mod">
	<span class="ibox"><svg width="8" height="8" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" ><path d="M10 18v-7"/><path d="M11.12 2.198a2 2 0 0 1 1.76.006l7.866 3.847c.476.233.31.949-.22.949H3.474c-.53 0-.695-.716-.22-.949z"/><path d="M14 18v-7"/><path d="M18 18v-7"/><path d="M3 22h18"/><path d="M6 18v-7"/></svg></span>
	<span class="col">
		<span class="ttl">Anleihen</span>
		<span class="desc">Kupon, Zinsen, Bonität und der Risikopuffer im Depot.</span>
		<span class="tag">PFLICHT FÜR ANLEIHEN</span>
		<span class="lockrow"><svg width="6" height="6" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" ><rect width="18" height="11" x="3" y="11" rx="2" ry="2"/><path d="M7 11V7a5 5 0 0 1 10 0v4"/></svg><span>Schließe zuerst den vorherigen Pfad ab</span></span>
	</span>
</Layer>
</LayerStage>

<style>
	/* Port of tutorial/_engine/skill_tree.tsx, compressed ~0.4-0.5x.
	   Tokens = globals.css .dark: card #171717, muted #262626,
	   primary #e5e5e5, primary-fg #171717, foreground #fafafa,
	   muted-foreground #a1a1a1, border rgba(255,255,255,.1). */
	:global(.layer.head) {
		display: flex;
		justify-content: space-between;
		align-items: center;
		color: #fafafa;
	}
	.h1 {
		font-size: 11px;
		font-weight: 700;
		line-height: 1.3;
	}
	.sub {
		font-size: 7px;
		color: #a1a1a1;
	}
	.chips {
		display: flex;
		gap: 4px;
	}
	.chip {
		display: flex;
		align-items: center;
		gap: 3px;
		background: #171717;
		border: 1px solid rgba(255, 255, 255, 0.1);
		border-radius: 8px;
		padding: 3px 6px;
		font-size: 7.5px;
		line-height: 1.3;
		font-weight: 600;
		font-variant-numeric: tabular-nums;
		color: #fafafa;
	}
	.spark,
	.flame {
		display: flex;
	}
	.spark {
		color: #e5e5e5;
	}
	.flame {
		color: #a1a1a1; /* streak 0: muted, no fill */
	}
	:global(.layer.card) {
		display: flex;
		align-items: flex-start;
		gap: 5px;
		padding: 7px;
		background: #171717;
		border: 1px solid rgba(255, 255, 255, 0.1);
		border-radius: 8px;
		color: #fafafa;
	}
	.ibox {
		flex: none;
		display: flex;
		align-items: center;
		justify-content: center;
		width: 17px;
		height: 17px;
		border-radius: 5px;
		background: rgba(229, 229, 229, 0.1);
		color: #e5e5e5;
	}
	.col {
		display: flex;
		flex-direction: column;
		min-width: 0;
	}
	.ttl {
		font-size: 8px;
		font-weight: 700;
		line-height: 1.2;
	}
	.desc {
		font-size: 7px;
		line-height: 1.3;
		color: #a1a1a1;
	}
	.tag {
		margin-top: 2px;
		font-size: 7px;
		line-height: 1.2;
		font-weight: 600;
		letter-spacing: 0.05em;
		color: #a1a1a1;
	}
	.lockrow {
		display: flex;
		align-items: flex-start;
		gap: 2px;
		margin-top: 2px;
		font-size: 7px;
		line-height: 1.2;
		color: #a1a1a1;
	}
	.lockrow :global(svg) {
		flex: none;
		margin-top: 1px;
	}
	:global(.layer.line) {
		background: #262626;
		border-radius: 1px;
	}
	:global(.layer.node) {
		width: 100px;
		display: flex;
		flex-direction: column;
		align-items: center;
		gap: 4px;
	}
	.wrap {
		position: relative;
		display: flex;
	}
	.disc {
		position: relative;
		box-sizing: border-box;
		border-radius: 50%;
		border-bottom: 2px solid;
		display: flex;
		align-items: center;
		justify-content: center;
		background: #262626;
		color: #a1a1a1;
		border-color: rgba(255, 255, 255, 0.12);
	}
	:global(.layer.active) .disc {
		background: #e5e5e5;
		color: #171717;
		border-color: rgba(250, 250, 250, 0.3);
	}
	.halo {
		position: absolute;
		left: 50%;
		top: 50%;
		width: 42px;
		height: 42px;
		margin: -21px 0 0 -21px;
		border-radius: 50%;
		background: #262626;
	}
	.nlabel {
		font-size: 7.5px;
		font-weight: 500;
		line-height: 1.2;
		text-align: center;
		white-space: nowrap;
		color: #fafafa;
	}
	:global(.layer.active) .nlabel {
		font-weight: 600;
	}
	:global(.layer.locked) .nlabel {
		color: #a1a1a1;
	}
</style>
