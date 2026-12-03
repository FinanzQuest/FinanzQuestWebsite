// All page copy in both languages. German is the original; English is a translation.
// Components read the active dictionary via getCopy() (set once per page with setCopy()).
import { getContext, setContext } from 'svelte';

export type Locale = 'de' | 'en';

const de = {
	locale: 'de' as Locale,
	htmlLang: 'de',
	ogLocale: 'de_DE',
	path: '/',
	meta: {
		title: 'FinanzQuest – Finanzbildung für den Unterricht',
		description:
			'FinanzQuest ist eine Web-App für den Wirtschaftsunterricht. Schüler:innen lernen Zinseszins und ETFs kennen und legen dann mit Spielgeld zu echten Kursen an.',
		ogImageAlt: 'FinanzQuest-Logo auf grünem Lichtverlauf'
	},
	header: {
		navLabel: 'Hauptnavigation',
		results: 'Ergebnisse',
		app: 'Die App',
		teachers: 'Für Lehrkräfte',
		cta: 'Ausprobieren',
		// language switcher: links to the other language
		switchLabel: 'English',
		switchShort: 'EN',
		switchHref: '/en/',
		switchLang: 'en'
	},
	hero: {
		badge: 'Bundeswettbewerb Jugend forscht 2026',
		title: 'Investieren lernen, bevor es ernst wird.',
		text: 'FinanzQuest ist eine Web-App für den Wirtschaftsunterricht. Schüler:innen lernen Zinseszins und ETFs kennen und legen dann mit Spielgeld zu echten Kursen an.',
		cta: 'Jetzt ausprobieren',
		note: 'Kostenlos und Open Source'
	},
	stats: {
		title: 'An meiner Schule getestet und mit Pre- und Post-Test gemessen.',
		meta: 'Pilot · Mai 2026 · Klassen 9 & 11',
		gain: '+122 %',
		gainLabel: 'Wissenszuwachs in einer Unterrichtseinheit (Klasse 11)',
		chartLabel: 'Richtige Antworten, Klasse 11',
		before: 'vorher',
		after: 'nachher',
		percent: (n: number) => `${n} %`,
		students: '38',
		studentsLabel: 'Schüler:innen im ersten Pilotdurchlauf',
		interest: '63 %',
		interestLabel: 'interessieren sich danach mehr für ihre finanzielle Zukunft',
		rating: '4,25',
		ratingOf: ' / 5',
		ratingLabel: 'Weiterempfehlung durch die Schüler:innen'
	},
	problem: {
		title: 'Das Interesse ist da, nur das Wissen fehlt.',
		surveyA: '71 %',
		surveyVs: 'vs.',
		surveyB: '31 %',
		surveyText:
			'71 % der Jugendlichen interessieren sich für Finanzthemen, nur 31 % fühlen sich ausreichend informiert.',
		surveySource: '(MetallRente Jugendstudie 2025)',
		gradeValue: 'Klasse 7',
		gradeText:
			'In Sachsen-Anhalt wird Wirtschaft ab Klasse 7 Pflichtfach, und Lehrkräfte brauchen Material, das sie ohne Vorbereitung einsetzen können.',
		fundingValue: '540 €',
		fundingText:
			'staatliche Förderung pro Jahr gibt es für das neue Altersvorsorgedepot. Wer das Depot nutzen soll, muss langfristiges Investieren verstehen.'
	},
	app: {
		pathLabel: 'Lernpfad',
		pathTitle: 'Vom Zinseszins bis zur Anlegerpsychologie.',
		pathText:
			'Die Lektionen führen von „Warum vorsorgen?“ bis zu ETFs und Sparplan, danach geht es um Aktien, Anleihen und Anlegerpsychologie. XP und Streaks halten die Klasse dran.',
		depotLabel: 'Depot-Simulation',
		depotTitle: 'Ein eigenes Depot, angelegt auf lange Sicht.',
		depotText:
			'Über 1.000 Aktien, ETFs, Anleihen und Rohstoffe mit tagesaktuellen Kursen. Schüler:innen bauen ein eigenes Depot auf und vergleichen sich im Leaderboard.'
	},
	classroom: {
		title: 'So läuft es im Unterricht.',
		steps: [
			{
				title: 'Wissen aufbauen',
				text: 'Die Klasse arbeitet den Lernpfad durch, die Lehrkraft vertieft im Plenum.'
			},
			{
				title: 'Selbst investieren',
				text: 'Jede:r legt im eigenen Depot an, mit dem, was die Klasse gerade gelernt hat.'
			},
			{
				title: 'Gemeinsam reflektieren',
				text: 'Die Lehrkraft sieht alle Depots live und bespricht die Entscheidungen mit der Klasse.'
			}
		]
	},
	trust: {
		openSource: 'Open Source',
		ownServer: 'Eigener Server, keine Datenweitergabe',
		nonProfit: 'Ohne Gewinnabsicht',
		jufo: 'Bundeswettbewerb Jugend forscht 2026'
	},
	cta: {
		title: 'In fünf Minuten zeigt sich, ob FinanzQuest in den Unterricht passt.',
		button: 'FinanzQuest öffnen',
		pilot: 'Pilot an der eigenen Schule: johannes@finanzquest.app'
	},
	footer: {
		credit: 'FinanzQuest · ein Projekt von Johannes Schmidt',
		imprint: 'Impressum',
		privacy: 'Datenschutz',
		// the legal pages exist in German only
		legalLang: undefined as string | undefined
	},
	showcases: {
		depot: 'Depot-Ansicht der FinanzQuest-App',
		path: 'Lernpfad der FinanzQuest-App',
		search: 'Wertpapiersuche der FinanzQuest-App'
	}
};

export type Copy = typeof de;

const en: Copy = {
	locale: 'en',
	htmlLang: 'en',
	ogLocale: 'en_US',
	path: '/en/',
	meta: {
		title: 'FinanzQuest: Financial literacy for the classroom',
		description:
			'FinanzQuest is a web app for economics classes. Students learn about compound interest and ETFs, then invest play money at real market prices.',
		ogImageAlt: 'FinanzQuest logo on a green light gradient'
	},
	header: {
		navLabel: 'Main navigation',
		results: 'Results',
		app: 'The app',
		teachers: 'For teachers',
		cta: 'Try it',
		switchLabel: 'Deutsch',
		switchShort: 'DE',
		switchHref: '/',
		switchLang: 'de'
	},
	hero: {
		badge: 'Jugend forscht 2026 national competition',
		title: 'Learn to invest before it counts.',
		text: 'FinanzQuest is a web app for economics classes. Students learn about compound interest and ETFs, then invest play money at real market prices.',
		cta: 'Try it now',
		note: 'Free and open source'
	},
	stats: {
		title: 'Tested at my school and measured with a pre- and post-test.',
		meta: 'Pilot · May 2026 · Grades 9 & 11',
		gain: '+122%',
		gainLabel: 'knowledge gain in one teaching unit (grade 11)',
		chartLabel: 'Correct answers, grade 11',
		before: 'before',
		after: 'after',
		percent: (n: number) => `${n}%`,
		students: '38',
		studentsLabel: 'students in the first pilot run',
		interest: '63%',
		interestLabel: 'are more interested in their financial future afterwards',
		rating: '4.25',
		ratingOf: ' / 5',
		ratingLabel: 'average rating when students were asked whether they would recommend it'
	},
	problem: {
		title: 'Young people are interested in money but lack the knowledge.',
		surveyA: '71%',
		surveyVs: 'vs.',
		surveyB: '31%',
		surveyText: '71% of young people are interested in finance, but only 31% feel well informed.',
		surveySource: '(MetallRente youth study 2025)',
		gradeValue: 'Grade 7',
		gradeText:
			'Saxony-Anhalt is making economics a compulsory subject from grade 7, and teachers need material they can use without preparation.',
		fundingValue: '€540',
		fundingText:
			"a year in state funding goes to Germany's new retirement savings account. Anyone expected to use the account has to understand long-term investing."
	},
	app: {
		pathLabel: 'Learning path',
		pathTitle: 'From compound interest to investor psychology.',
		pathText:
			'The lessons run from "Why save for retirement?" to ETFs and savings plans, then move on to stocks, bonds and investor psychology. XP and streaks keep the class going.',
		depotLabel: 'Portfolio simulation',
		depotTitle: 'A portfolio of their own, built for the long run.',
		depotText:
			'More than 1,000 stocks, ETFs, bonds and commodities with daily prices. Students build their own portfolio and compare themselves on the leaderboard.'
	},
	classroom: {
		title: 'How a lesson runs.',
		steps: [
			{
				title: 'Build knowledge',
				text: 'The class works through the learning path while the teacher goes deeper in a whole-class discussion.'
			},
			{
				title: 'Invest',
				text: 'Every student invests in their own portfolio, using what the class has just learned.'
			},
			{
				title: 'Reflect together',
				text: 'The teacher sees every portfolio live and talks through the decisions with the class.'
			}
		]
	},
	trust: {
		openSource: 'Open source',
		ownServer: 'Own server, no data sharing',
		nonProfit: 'Non-profit',
		jufo: 'Jugend forscht 2026 national competition'
	},
	cta: {
		title: 'Five minutes are enough to see whether FinanzQuest fits your teaching.',
		button: 'Open FinanzQuest',
		pilot: 'Run a pilot at your school: johannes@finanzquest.app'
	},
	footer: {
		credit: 'FinanzQuest · a project by Johannes Schmidt',
		imprint: 'Legal notice (German)',
		privacy: 'Privacy policy (German)',
		legalLang: 'de'
	},
	showcases: {
		depot: 'Portfolio view of the FinanzQuest app',
		path: 'Learning path of the FinanzQuest app',
		search: 'Security search of the FinanzQuest app'
	}
};

export const copy: Record<Locale, Copy> = { de, en };

const KEY = Symbol('copy');
export const setCopy = (c: Copy) => setContext(KEY, c);
export const getCopy = () => getContext<Copy>(KEY);
