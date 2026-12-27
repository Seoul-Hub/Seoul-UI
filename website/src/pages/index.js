import clsx from 'clsx';
import Link from '@docusaurus/Link';
import useDocusaurusContext from '@docusaurus/useDocusaurusContext';
import Layout from '@theme/Layout';
import Heading from '@theme/Heading';
import styles from './index.module.css';

const features = [
  {
    title: '15 Elements',
    text: 'Dropdown, Toggle, Tracker, Slider, Segmented, CardGrid, Pager, Colorpicker, and more — one consistent API.',
  },
  {
    title: 'Themes & Custom Colors',
    text: 'Midnight Blue, Seoul Midnight, Seoul Violet, plus your own custom theme tokens.',
  },
  {
    title: 'Config Built In',
    text: 'Flag-based saving, named configs, Auto Save, and Auto Load without extra wiring.',
  },
  {
    title: 'Custom Features',
    text: 'Build Party-style screens from generic Elements such as CardGrid + Pager.',
  },
];

function Feature({title, text}) {
  return (
    <div className={clsx('col col--3', styles.feature)}>
      <div className={styles.featureCard}>
        <Heading as="h3">{title}</Heading>
        <p>{text}</p>
      </div>
    </div>
  );
}

export default function Home() {
  const {siteConfig} = useDocusaurusContext();
  return (
    <Layout title="Seoul UI" description={siteConfig.tagline}>
      <header className={styles.hero}>
        <div className="container">
          <p className={styles.eyebrow}>v0.1.0 beta · Roblox UI Library</p>
          <Heading as="h1" className={styles.title}>
            Seoul UI
          </Heading>
          <p className={styles.subtitle}>{siteConfig.tagline}</p>
          <div className={styles.buttons}>
            <Link className="button button--primary button--lg" to="/docs/introduction">
              Get Started
            </Link>
            <Link className="button button--secondary button--lg" to="/docs/elements/dropdown">
              Browse Elements
            </Link>
          </div>
          <div className={styles.code}>
            <div className={styles.codeHeader}>
              <span className={styles.dotRed} />
              <span className={styles.dotYellow} />
              <span className={styles.dotGreen} />
              <span className={styles.codeTitle}>seoul@ui: ~/loadstring</span>
              <button
                type="button"
                className={styles.copyButton}
                onClick={() =>
                  navigator.clipboard.writeText(
                    'local SeoulUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/Seoul-Hub/Seoul-UI/main/SeoulUI.lua"))()',
                  )
                }>
                Copy
              </button>
            </div>
            <code>
              local SeoulUI = loadstring(game:HttpGet(&quot;https://raw.githubusercontent.com/Seoul-Hub/Seoul-UI/main/SeoulUI.lua&quot;))()
            </code>
          </div>
          <img
            className={styles.showcase}
            src="img/showcase.svg"
            alt="Seoul UI showcase"
          />
        </div>
      </header>
      <main>
        <section className={styles.features}>
          <div className="container">
            <div className="row">
              {features.map((feature) => (
                <Feature key={feature.title} {...feature} />
              ))}
            </div>
          </div>
        </section>
        <section className={styles.themes}>
          <div className="container">
            <Heading as="h2">Themes</Heading>
            <p>Start with a built-in theme, then make it yours.</p>
            <img src="img/showcase-themes.svg" alt="Seoul UI themes showcase" />
            <div className={styles.buttons}>
              <Link className="button button--primary button--lg" to="/docs/themes">
                Explore Themes
              </Link>
            </div>
          </div>
        </section>
      </main>
    </Layout>
  );
}
