<script lang="ts">
	import LayerStage from '../LayerStage.svelte';
	import Layer from '../Layer.svelte';
	import Logo from '../Logo.svelte';
	import { onMount } from 'svelte';
	import { getCopy } from '$lib/i18n';
	const c = getCopy();

	// Sidebar mock data (from the design brief).
	const nav = [
		{
			label: 'Depot',
			items: [
				{ title: 'Mein Depot', icon: 'home', active: true },
				{ title: 'Transaktionen', icon: 'swap' },
				{ title: 'Sparplan', icon: 'piggy' }
			]
		},
		{ label: 'Markt', items: [{ title: 'Wertpapiersuche', icon: 'filter' }] },
		{ label: 'Wissen', items: [{ title: 'Tutorial', icon: 'bulb' }] },
		{ label: 'Wettbewerb', items: [{ title: 'Leaderboard', icon: 'trophy' }] }
	];

	const positions = [
		{ z: 35, top: 321, badge: 'CW8', name: 'MSCI World ETF (Amundi)' },
		{ z: 48, top: 348, badge: 'IS3', name: 'MSCI Emerging Markets ETF (iShares)' },
		{ z: 60, top: 375, badge: 'BND', name: 'Euro-Staatsanleihen ETF (Xtrackers)' }
	];

	// Monte Carlo price simulation: one geometric random walk per position with a
	// low daily volatility and an upward drift. The depot total is the sum of the
	// positions, so its return is their value-weighted average. A fixed seed keeps
	// the prerendered frame and the hydrated frame identical; the first frame ends
	// on a total of 52.318,60 € (the brief's depot value), split about 60/20/20.
	const N = 30; // trading days in the 1M window
	const W = 450;
	const TOP = 20;
	const BOTTOM = 146;
	const TIP_INDEX = Math.round((160 / W) * (N - 1)); // x of the tooltip layer
	const START_DAY = Date.UTC(2026, 10, 28);
	const BASELINE = 50000; // starting capital, the chart's fixed reference line
	const CAP = 0.1; // drift fades to zero at +10 % above the baseline
	const assets = [
		{ end: 31400, mu: 0.0014, sigma: 0.005 }, // developed-market equities
		{ end: 10450, mu: 0.0012, sigma: 0.007 }, // emerging-market equities
		{ end: 10468.6, mu: 0.0004, sigma: 0.0015 } // government bonds
	];

	function mulberry32(seed: number) {
		return () => {
			seed = (seed + 0x6d2b79f5) | 0;
			let t = Math.imul(seed ^ (seed >>> 15), 1 | seed);
			t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
			return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
		};
	}
	const rand = mulberry32(12);
	const gauss = () => Math.sqrt(-2 * Math.log(1 - rand())) * Math.cos(2 * Math.PI * rand());
	// drift = how strongly the price trends upward; 1 = full, 0 = none
	const step = (v: number, a: (typeof assets)[number], drift = 1) =>
		v * Math.exp(a.mu * drift - a.sigma ** 2 / 2 + a.sigma * gauss());

	function history(a: (typeof assets)[number]) {
		const s = [1];
		for (let i = 1; i < N; i++) s.push(step(s[i - 1], a));
		const k = a.end / s[N - 1];
		return s.map((v) => v * k);
	}

	let series = $state(assets.map(history));
	let day = $state(0);
	let chartEl: HTMLElement;

	const num = new Intl.NumberFormat('de-DE', { minimumFractionDigits: 2, maximumFractionDigits: 2 });
	const int = new Intl.NumberFormat('de-DE', { maximumFractionDigits: 0 });
	const date = new Intl.DateTimeFormat('de-DE', { day: '2-digit', month: '2-digit', year: 'numeric', timeZone: 'UTC' });
	const sign = (v: number) => (v < 0 ? '-' : '+');

	const totals = $derived(series[0].map((_, i) => series.reduce((sum, s) => sum + s[i], 0)));
	const today = $derived(totals[N - 1] - totals[N - 2]);
	const rows = $derived(
		positions.map((p, i) => {
			const s = series[i];
			const change = s[N - 1] / s[0] - 1;
			return { ...p, value: `${num.format(s[N - 1])} €`, change: `${sign(change)}${num.format(Math.abs(change) * 100)} %`, win: change >= 0 };
		})
	);
	const chart = $derived.by(() => {
		const lo = Math.min(BASELINE, ...totals);
		const hi = Math.max(BASELINE, ...totals);
		const y = (v: number) => BOTTOM - ((v - lo) / (hi - lo || 1)) * (BOTTOM - TOP);
		const pts = totals.map((v, i) => `${((i * W) / (N - 1)).toFixed(1)} ${y(v).toFixed(1)}`).join(' L');
		const baseY = y(BASELINE);
		const base = baseY.toFixed(1);
		// where the start value sits between the top and bottom of the curve (0..1)
		const offset = `${(((baseY - TOP) / (BOTTOM - TOP)) * 100).toFixed(2)}%`;
		return { line: `M${pts}`, fill: `M${pts} L${W} ${base} L0 ${base}Z`, base, offset };
	});
	const tipDate = $derived(date.format(START_DAY + (day - (N - 1 - TIP_INDEX)) * 86400000));

	onMount(() => {
		if (matchMedia('(prefers-reduced-motion: reduce)').matches) return;
		let visible = false;
		const io = new IntersectionObserver(([e]) => (visible = e.isIntersecting));
		io.observe(chartEl);
		const id = setInterval(() => {
			if (!visible || document.hidden) return;
			// the further the depot is above the baseline, the weaker the upward drift,
			// so the curve stays in a calm band instead of climbing away forever
			const drift = 1 - (totals[N - 1] / BASELINE - 1) / CAP;
			series = series.map((s, i) => [...s.slice(1), step(s[N - 1], assets[i], drift)]);
			day++;
		}, 1200);
		return () => {
			clearInterval(id);
			io.disconnect();
		};
	});
</script>

{#snippet icon(name: string)}
	<svg class="ico" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
		{#if name === 'home'}
			<path d="M15 21v-8a1 1 0 0 0-1-1h-4a1 1 0 0 0-1 1v8" /><path d="M3 10a2 2 0 0 1 .709-1.528l7-5.999a2 2 0 0 1 2.582 0l7 5.999A2 2 0 0 1 21 10v9a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z" />
		{:else if name === 'swap'}
			<path d="M8 3 4 7l4 4" /><path d="M4 7h16" /><path d="m16 21 4-4-4-4" /><path d="M20 17H4" />
		{:else if name === 'piggy'}
			<path d="M11 17h3v2a1 1 0 0 0 1 1h2a1 1 0 0 0 1-1v-3a3.16 3.16 0 0 0 2-2h1a1 1 0 0 0 1-1v-2a1 1 0 0 0-1-1h-1a5 5 0 0 0-2-4V3a4 4 0 0 0-3.2 1.6l-.3.4H11a6 6 0 0 0-6 6v1a5 5 0 0 0 2 4v3a1 1 0 0 0 1 1h2z" /><path d="M16 10h.01" /><path d="M2 8v1a2 2 0 0 0 2 2h1" />
		{:else if name === 'filter'}
			<path d="M3 6h18" /><path d="M7 12h10" /><path d="M10 18h4" />
		{:else if name === 'bulb'}
			<path d="M15 14c.2-1 .7-1.7 1.5-2.5 1-.9 1.5-2.2 1.5-3.5A6 6 0 0 0 6 8c0 1 .2 2.2 1.5 3.5.7.7 1.3 1.5 1.5 2.5" /><path d="M9 18h6" /><path d="M10 22h4" />
		{:else if name === 'trophy'}
			<path d="M6 9H4.5a2.5 2.5 0 0 1 0-5H6" /><path d="M18 9h1.5a2.5 2.5 0 0 0 0-5H18" /><path d="M4 22h16" /><path d="M10 14.66V17c0 .55-.47.98-1.04 1.21C7.85 18.75 7 20.24 7 22" /><path d="M14 14.66V17c0 .55.47.98 1.04 1.21C16.15 18.75 17 20.24 17 22" /><path d="M18 2H6v7a6 6 0 0 0 12 0V2Z" />
		{:else if name === 'search'}
			<circle cx="11" cy="11" r="8" /><path d="m21 21-4.3-4.3" />
		{:else if name === 'line'}
			<path d="M3 3v16a2 2 0 0 0 2 2h16" /><path d="m19 9-5 5-4-4-3 3" />
		{:else if name === 'table'}
			<rect width="18" height="18" x="3" y="3" rx="2" /><path d="M12 21v-6" /><path d="M12 9V3" /><path d="M3 15h18" /><path d="M3 9h18" />
		{:else if name === 'pie'}
			<path d="M21 12c.552 0 1.005-.449.95-.998a10 10 0 0 0-8.953-8.951c-.55-.055-.998.398-.998.95v8a1 1 0 0 0 1 1z" /><path d="M21.21 15.89A10 10 0 1 1 8 2.83" />
		{/if}
	</svg>
{/snippet}

<LayerStage label={c.showcases.depot} height={560} ambient>
	<Layer z={10} style="left:10px;top:10px;width:128px;height:420px">
		<div class="box sidebar">
			<div class="brand"><Logo size={22} /><span class="wordmark">finanzquest</span></div>
			<div class="search">{@render icon('search')}<span>Wertpapiersuche...</span></div>
			{#each nav as group}
				<div class="group">
					<span class="group-label">{group.label}</span>
					{#each group.items as item}
						<div class="item">{@render icon(item.icon)}<span>{item.title}</span></div>
					{/each}
				</div>
			{/each}
			<div class="depot"><span>Wacher Luchs</span><svg class="ico" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="m6 9 6 6 6-6" /></svg></div>
		</div>
	</Layer>

	<Layer z={20} style="left:156px;top:118px;width:450px;height:165px">
		<div class="box chart" bind:this={chartEl}>
			<svg width="450" height="165" viewBox="0 0 450 165" preserveAspectRatio="none">
				<defs>
					<!-- split gradients of the app's AreaChart (components/charts/area.tsx):
					     win above the start value, loss below, hard stop at the start value -->
					<linearGradient id="dep-fill" gradientUnits="userSpaceOnUse" x1="0" y1={TOP} x2="0" y2={BOTTOM}>
						<stop offset="0" stop-color="#40d978" stop-opacity="0.35" />
						<stop offset={chart.offset} stop-color="#40d978" stop-opacity="0.1" />
						<stop offset={chart.offset} stop-color="#f0508c" stop-opacity="0.1" />
						<stop offset="1" stop-color="#f0508c" stop-opacity="0.35" />
					</linearGradient>
					<linearGradient id="dep-line" gradientUnits="userSpaceOnUse" x1="0" y1={TOP} x2="0" y2={BOTTOM}>
						<stop offset="0" stop-color="#40d978" />
						<stop offset={chart.offset} stop-color="#40d978" />
						<stop offset={chart.offset} stop-color="#f0508c" />
						<stop offset="1" stop-color="#f0508c" />
					</linearGradient>
				</defs>
				<path d={chart.fill} fill="url(#dep-fill)" />
				<path d="M0 151 L450 151" stroke="#fafafa" stroke-opacity="0.35" stroke-width="1" />
				<path d="M0 {chart.base} L450 {chart.base}" stroke="#fafafa" stroke-opacity="0.5" stroke-width="0.5" stroke-dasharray="6 3" />
				<path d={chart.line} fill="none" stroke="url(#dep-line)" stroke-width="2" />
			</svg>
			<span class="tick">Heute</span>
		</div>
	</Layer>

	<Layer z={30} style="left:156px;top:288px;width:450px;height:28px">
		<div class="box timebar">
			<span class="tabs">
				<span class="tab on">{@render icon('line')}</span>
				<span class="tab">{@render icon('table')}</span>
				<span class="tab">{@render icon('pie')}</span>
			</span>
			<span class="ranges"><span>1T</span><span>5T</span><span class="on">1M</span><span>1J</span></span>
		</div>
	</Layer>

	<Layer z={42} style="left:156px;top:16px;width:270px;height:96px">
		<div class="box value">
			<div class="muted label">Depotwert · Wacher Luchs</div>
			<div class="total">{num.format(totals[N - 1])} €</div>
			<div class="stats muted">
				<span>HEUTE <b class:win={today >= 0} class:loss={today < 0}>{sign(today)}{int.format(Math.abs(today))} €</b></span>
				<span>MONAT <b class="muted">–</b></span>
				<span>JAHR <b class="muted">–</b></span>
				<span>CASH <b>0 €</b></span>
			</div>
		</div>
	</Layer>

	{#each rows as p}
		<Layer z={p.z} style="left:156px;top:{p.top}px;width:450px;height:24px">
			<div class="box row">
				<span class="badge">{p.badge}</span>
				<span class="name">{p.name}</span>
				<span class="num strong">{p.value}</span>
				<span class="num change" class:win={p.win} class:loss={!p.win}>{p.change}</span>
			</div>
		</Layer>
	{/each}

	<Layer z={85} style="left:316px;top:136px;width:96px">
		<div class="box tip">
			<div class="tip-date">{tipDate}</div>
			<div class="num">{num.format(totals[TIP_INDEX])} €</div>
		</div>
	</Layer>
</LayerStage>

<style>
	/* Colors are the React app's dark theme (globals.css .dark) resolved to hex. */
	.box {
		width: 100%;
		height: 100%;
		box-sizing: border-box;
		color: #fafafa;
		font-family: Inter, sans-serif;
	}
	.num,
	.total,
	.stats b {
		font-family: 'JetBrains Mono', monospace;
		font-variant-numeric: tabular-nums;
	}
	.muted {
		color: #a3a3a3;
	}
	.loss {
		color: #f0508c;
	}
	.win {
		color: #40d978;
	}
	.ico {
		width: 10px;
		height: 10px;
		flex: none;
	}

	/* sidebar (bg-sidebar, rounded-2xl, border) */
	.sidebar {
		background: #171717;
		border: 1px solid #262626;
		border-radius: 12px;
		padding: 12px 8px;
		display: flex;
		flex-direction: column;
		gap: 6px;
		font-size: 10px;
		overflow: hidden;
	}
	.brand {
		display: flex;
		align-items: center;
		gap: 6px;
		padding: 0 4px 4px;
	}
	.wordmark {
		font-family: Newsreader, serif;
		font-weight: 500;
		font-size: 17px;
		line-height: 1;
	}
	.search {
		display: flex;
		align-items: center;
		gap: 4px;
		background: #0a0a0a;
		border-radius: 999px;
		padding: 6px 5px;
		color: #a3a3a3;
		white-space: nowrap;
		overflow: hidden;
	}
	.group {
		display: flex;
		flex-direction: column;
		gap: 3px;
	}
	.group-label {
		font-size: 8px;
		font-weight: 500;
		color: rgba(250, 250, 250, 0.7);
		padding: 2px 6px 0;
	}
	.item {
		display: flex;
		align-items: center;
		gap: 6px;
		border-radius: 8px;
		padding: 4px 6px;
		white-space: nowrap;
		overflow: hidden;
	}
	.depot {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-top: auto;
		background: rgba(10, 10, 10, 0.5);
		border-radius: 8px;
		padding: 6px 8px;
	}

	/* area chart */
	.chart {
		overflow: hidden;
		position: relative;
	}
	.tick {
		position: absolute;
		right: 6px;
		bottom: 1px;
		font-size: 7px;
		color: #a3a3a3;
	}
	.chart svg {
		display: block;
	}

	/* chart tabs + interval toggles: pill (border, bg-muted/50), TabsList (bg-muted, p-[3px]), toggles (rounded-2xl, on = bg-muted) */
	.timebar {
		background: rgba(38, 38, 38, 0.5);
		border: 1px solid rgba(255, 255, 255, 0.1);
		border-radius: 999px;
		display: flex;
		align-items: center;
		justify-content: space-between;
		padding: 0 5px;
		font-size: 9px;
		font-weight: 500;
	}
	.tabs {
		display: flex;
		align-items: center;
		gap: 0;
		background: #262626;
		border-radius: 12px;
		padding: 2px;
		height: 20px;
		box-sizing: border-box;
	}
	.tab {
		display: flex;
		align-items: center;
		justify-content: center;
		padding: 0 6px;
		height: 100%;
		border-radius: 10px;
		color: #a3a3a3;
	}
	.tab .ico {
		width: 11px;
		height: 11px;
	}
	.tab.on {
		background: rgba(255, 255, 255, 0.05);
		border: 1px solid rgba(255, 255, 255, 0.15);
		color: #fafafa;
	}
	.ranges {
		display: flex;
		gap: 3px;
		align-items: center;
	}
	.ranges span {
		display: flex;
		align-items: center;
		height: 20px;
		min-width: 20px;
		justify-content: center;
		padding: 0 6px;
		border-radius: 10px;
		box-sizing: border-box;
	}
	.ranges .on {
		background: #262626;
		color: #fafafa;
	}

	/* portfolio value */
	.value {
		padding: 2px 0;
	}
	.label {
		font-size: 9px;
	}
	.total {
		font-weight: 800;
		font-size: 34px;
		line-height: 1.25;
		letter-spacing: -1.5px;
	}
	.stats {
		display: flex;
		gap: 14px;
		font-size: 9px;
		text-transform: uppercase;
		letter-spacing: 0.05em;
		margin-top: 4px;
	}
	.stats b {
		display: block;
		font-size: 12px;
		font-weight: 700;
		color: #fafafa;
		letter-spacing: 0;
		margin-top: 2px;
	}
	.stats b.win {
		color: #40d978;
	}
	.stats b.loss {
		color: #f0508c;
	}
	.stats b.muted {
		color: #fafafa;
	}

	/* position rows (rounded-2xl border, grid) */
	.row {
		border: 1px solid #262626;
		border-radius: 10px;
		display: flex;
		align-items: center;
		gap: 8px;
		padding: 0 10px;
		font-size: 9px;
	}
	.badge {
		width: 16px;
		height: 16px;
		border-radius: 4px;
		background: #262626;
		color: #a3a3a3;
		font-size: 6px;
		display: flex;
		align-items: center;
		justify-content: center;
	}
	.name {
		flex: 1;
		font-weight: 600;
		white-space: nowrap;
		overflow: hidden;
		text-overflow: ellipsis;
	}
	.strong {
		font-weight: 700;
	}
	.change {
		width: 56px;
		text-align: right;
		padding-left: 8px;
		border-left: 1px solid rgba(255, 255, 255, 0.05);
	}

	/* chart tooltip */
	.tip {
		background: #171717;
		border: 1px solid rgba(255, 255, 255, 0.1);
		border-radius: 8px;
		padding: 7px 9px;
		font-size: 9px;
		box-shadow: 0 14px 30px rgba(0, 0, 0, 0.6);
	}
	.tip-date {
		font-weight: 600;
		border-bottom: 1px solid rgba(255, 255, 255, 0.1);
		padding-bottom: 4px;
		margin-bottom: 4px;
	}
	/* slight glow on the depot total only; keeps the stage's dark halo underneath */
	.total {
		text-shadow:
			0 1px 6px rgba(0, 0, 0, 0.9),
			0 0 12px rgba(255, 255, 255, 0.15);
	}
</style>
