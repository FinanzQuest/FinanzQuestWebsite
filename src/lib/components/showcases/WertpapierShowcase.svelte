<script lang="ts">
	import LayerStage from '../LayerStage.svelte';
	import Layer from '../Layer.svelte';
	import { getCopy } from '$lib/i18n';
	const c = getCopy();

	const uid = $props.id();

	const WIN = '#40d978';
	const LOSS = '#f0508c';

	const chips = ['Aktien', 'ETFs', 'Anleihen', 'Krypto', 'Rohstoffe'];
	const drops = ['ETF-Anbieter', 'Index'];

	// Rows form one list: flush against each other, row pitch = row height.
	const ROW_H = 45;
	// narrower than the 580px header: lifted rows grow towards the viewer and must stay inside the 620px plane
	const ROW_W = 520;
	const LIST_TOP = 146;

	// Static mock data from the design draft (sparkline points in an 80x32 box).
	const rows = [
		{ z: 30, top: LIST_TOP + ROW_H * 0, badge: '3M', bg: '#e2231a', fg: '#fff', name: '3M Company', ticker: 'MMM', pts: '0,30 10,26 20,28 30,20 40,22 50,14 60,16 70,8 80,10', up: true, price: '172,93 €', m3: '+15,4 %', y1: '+19,6 %', m3up: true },
		{ z: 42, top: LIST_TOP + ROW_H * 1, badge: 'AOS', bg: '#fff', fg: '#111', name: 'A. O. Smith Corp.', ticker: 'AOS', pts: '0,28 10,24 20,26 30,22 40,24 50,16 60,18 70,10 80,6', up: true, price: '61,31 €', m3: '+18,3 %', y1: '+9,6 %', m3up: true },
		{ z: 55, top: LIST_TOP + ROW_H * 2, badge: 'M', bg: '#3c8dd6', fg: '#fff', name: 'A.P. Moller-Maersk', ticker: 'MAERSK-A.CO', pts: '0,14 10,10 20,12 30,6 40,10 50,8 60,16 70,22 80,26', up: false, price: '18.810 €', m3: '−11,0 %', y1: '+47,5 %', m3up: false },
		{ z: 70, top: LIST_TOP + ROW_H * 3, badge: 'A2A', bg: '#1d6fb8', fg: '#fff', name: 'A2A S.p.A.', ticker: 'A2A.F', pts: '0,26 10,28 20,22 30,24 40,18 50,14 60,10 70,12 80,4', up: true, price: '41,78 €', m3: '+19,0 %', y1: '+25,4 %', m3up: true },
		{ z: 85, top: LIST_TOP + ROW_H * 4, badge: 'SKF', bg: '#1f5fae', fg: '#fff', name: 'AB SKF', ticker: 'SKF-B.ST', pts: '0,18 10,8 20,22 30,10 40,24 50,6 60,20 70,12 80,22', up: false, price: '262,8 €', m3: '−5,4 %', y1: '+7,1 %', m3up: false }
	];

	// Same math as the app's Sparkline (96x32 box, min/max normalised, 2px vertical margin).
	// The draft's point shapes are re-projected: draft y is inverted into a value first.
	function spark(pts: string) {
		const v = pts.split(' ').map((p) => 32 - Number(p.split(',')[1]));
		const min = Math.min(...v);
		const span = Math.max(...v) - min || 1;
		const step = 96 / (v.length - 1);
		const c = v.map((x, i) => `${(i * step).toFixed(1)},${(30 - ((x - min) / span) * 28).toFixed(1)}`);
		const line = 'M' + c.join('L');
		return { line, area: `${line}L96,32L0,32Z`, up: v[v.length - 1] >= v[0] };
	}
</script>

<LayerStage label={c.showcases.search} height={520} mirror>
	<Layer z={20} style="left:20px;top:16px;width:580px">
		<div class="head">
			<span class="title">Wertpapiersuche</span>
		</div>
	</Layer>

	<Layer z={20} class="count" style="left:20px;top:120px;width:580px">1–25 von 1195 Wertpapieren</Layer>

	<Layer z={30} class="search" style="left:20px;top:50px;width:580px;height:30px">
		<svg class="mag" width="10.4" height="10.4" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="11" cy="11" r="8" /><path d="m21 21-4.3-4.3" /></svg>
		Symbol, Name oder Beschreibung
	</Layer>

	<Layer z={42} class="chips" style="left:20px;top:90px;width:580px">
		{#each chips as c}
			<span class="toggle">{c}</span>
		{/each}
		{#each drops as d}
			<span class="sort drop">{d}<svg width="9" height="9" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="m6 9 6 6 6-6" /></svg></span>
		{/each}
		<span class="sortgroup">
			<span class="sort">
				<span class="muted">Sortieren:</span> Relevanz
				<svg width="9" height="9" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="m6 9 6 6 6-6" /></svg>
			</span>
			<span class="dir">
				<svg width="10.4" height="10.4" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="m3 16 4 4 4-4" /><path d="M7 20V4" /><path d="M11 4h10" /><path d="M11 8h7" /><path d="M11 12h4" /></svg>
			</span>
		</span>
	</Layer>

	{#each rows as r, i}
		{@const first = i === 0}
		{@const last = i === rows.length - 1}
		{@const sp = spark(r.pts)}
		{@const c = sp.up ? WIN : LOSS}
		<Layer z={r.z} lift={2} class="row {first ? 'first' : ''} {last ? 'last' : ''}" style="left:20px;top:{r.top}px;width:{ROW_W}px;height:{ROW_H}px">
			<span class="badge" style="background:{r.bg};color:{r.fg}">{r.badge}</span>
			<span class="id">
				<span class="nameline"><span class="name">{r.name}</span><span class="tag">Aktie</span></span>
				<span class="ticker">{r.ticker}</span>
			</span>
			<svg class="spark" viewBox="0 0 96 32" preserveAspectRatio="none" overflow="visible" style="color:{c}">
				<defs>
					<linearGradient id="{uid}-g{i}" x1="0" y1="0" x2="0" y2="1">
						<stop offset="0%" stop-color="currentColor" stop-opacity="0.35" />
						<stop offset="100%" stop-color="currentColor" stop-opacity="0" />
					</linearGradient>
				</defs>
				<path d={sp.area} fill="url(#{uid}-g{i})" stroke="none" />
				<path d={sp.line} fill="none" stroke="currentColor" stroke-width="1.5" stroke-linejoin="round" stroke-linecap="round" vector-effect="non-scaling-stroke" />
			</svg>
			<span class="price">{r.price}</span>
			<span class="change"><span class="val" style="color:{r.m3up ? WIN : LOSS}">{r.m3}</span><span class="lbl">3 Monate</span></span>
			<span class="change"><span class="val" style="color:{WIN}">{r.y1}</span><span class="lbl">1 Jahr</span></span>
			<span class="change dash"><span class="val">–</span></span>
		</Layer>
	{/each}
</LayerStage>

<style>
	/*
	 * Ported from the app's search page (dark theme), every Tailwind size x 0.65 to fit the plane.
	 * Tokens resolved to hex: background #0a0a0a, foreground #fafafa, muted-foreground #a1a1a1,
	 * border (white 10%) #232323, input (white 15%) #2f2f2f, input/50 field fill #1c1c1c, muted #262626.
	 */
	.head {
		color: #fafafa;
	}
	/* h1: text-2xl font-bold tracking-tight */
	.title {
		font-size: 15.6px;
		font-weight: 700;
		letter-spacing: -0.025em;
	}
	/* p: text-sm text-muted-foreground tabular-nums */
	:global(.count) {
		font-size: 9.1px;
		color: #a1a1a1;
		font-variant-numeric: tabular-nums;
	}
	/* Input: h-11 rounded-full bg-input/50 pl-9, text-sm, search icon size-4 at left-3 */
	:global(.search) {
		display: flex;
		align-items: center;
		gap: 5.6px;
		padding: 0 0 0 7.8px;
		background: #1c1c1c;
		border: 1px solid transparent;
		border-radius: 999px;
		font-size: 9.1px;
		color: #a1a1a1;
	}
	.mag {
		flex: none;
	}
	/* ToggleGroup (outline, spacing 2) + sort Button (outline sm) */
	:global(.chips) {
		display: flex;
		align-items: center;
		gap: 5.2px;
		font-size: 9.1px;
		font-weight: 500;
		color: #fafafa;
	}
	.toggle {
		display: inline-flex;
		align-items: center;
		justify-content: center;
		height: 20.8px;
		padding: 0 6.5px;
		border: 1px solid #2f2f2f;
		border-radius: 999px;
		white-space: nowrap;
	}
	.sortgroup {
		margin-left: auto;
		display: flex;
		align-items: center;
		gap: 2.6px;
	}
	.drop {
		margin-left: 0;
	}
	.sort {
		display: inline-flex;
		align-items: center;
		gap: 2.6px;
		height: 18.2px;
		padding: 0 7.8px;
		border: 1px solid #232323;
		border-radius: 999px;
		white-space: nowrap;
	}
	.muted {
		color: #a1a1a1;
	}
	.dir {
		width: 18.2px;
		height: 18.2px;
		display: flex;
		align-items: center;
		justify-content: center;
		border-radius: 999px;
	}
	/* ResultRow: px-4 py-3 gap-x-4 items-center; rows sit in a rounded-2xl bordered list on the page background */
	:global(.row) {
		display: flex;
		align-items: center;
		gap: 10.4px;
		padding: 0 10.4px;
		background: #0a0a0a;
		border: solid #232323;
		border-width: 0 1px 1px;
		border-bottom-color: #191919;
		color: #fafafa;
		font-size: 10.4px;
	}
	:global(.row.first) {
		border-top-width: 1px;
		border-radius: 10.4px 10.4px 0 0;
	}
	:global(.row.last) {
		border-bottom-color: #232323;
		border-radius: 0 0 10.4px 10.4px;
	}
	/* size-10 rounded-lg icon (colored stand-in for the logo) */
	.badge {
		width: 26px;
		height: 26px;
		flex: none;
		border-radius: 5.2px;
		font-size: 6.5px;
		font-weight: 600;
		line-height: 1;
		display: grid;
		place-items: center;
	}
	.id {
		flex: 1;
		min-width: 0;
		display: flex;
		flex-direction: column;
	}
	.nameline {
		display: flex;
		align-items: center;
		gap: 5.2px;
	}
	/* font-semibold truncate, text-base */
	.name {
		font-weight: 600;
		white-space: nowrap;
		overflow: hidden;
		text-overflow: ellipsis;
	}
	/* Badge outline: h-5 px-2 text-xs rounded-2xl border-border */
	.tag {
		flex: none;
		height: 13px;
		padding: 0 5.2px;
		display: inline-flex;
		align-items: center;
		font-size: 7.8px;
		font-weight: 500;
		border: 1px solid #232323;
		border-radius: 999px;
	}
	/* text-sm text-muted-foreground */
	.ticker {
		font-size: 9.1px;
		color: #a1a1a1;
	}
	/* Sparkline: h-8 w-24, enlarged 25% */
	.spark {
		flex: none;
		width: 64px;
		height: 26px;
	}
	/* text-right tabular-nums font-semibold, w-24 */
	.price {
		width: 62.4px;
		text-align: right;
		font-weight: 600;
		font-variant-numeric: tabular-nums;
	}
	/* Change: w-20, value tabular-nums font-medium, label text-xs muted */
	.change {
		width: 52px;
		display: flex;
		flex-direction: column;
		align-items: flex-end;
	}
	/* narrowed from 62.4px so the rows fit ROW_W without truncating names */
	.dash {
		width: 22px;
	}
	.val {
		font-weight: 500;
		font-variant-numeric: tabular-nums;
	}
	.lbl {
		font-size: 7.8px;
		color: #a1a1a1;
	}
</style>
