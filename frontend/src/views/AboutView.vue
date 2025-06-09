<template>
  <div class="about">
    <TitleBar title="About" subtitle="ethos" />

    <div class="hero card">
      <div class="hero-content">
        <h1 class="text-center">Purpose Beyond Profit</h1>
        <p class="text-center text-base hero-description">
          Praelexis is home to virtuosos—software engineers, data scientists, and machine learning
          architects who transform complex challenges into elegant solutions. Our culture thrives on
          intellectual curiosity and technical mastery.
        </p>
        <p class="text-center hero-tagline">
          <em>Praelexis crafts responsible AI for a sustainable future.</em>
        </p>
      </div>
    </div>

    <div class="etymology card">
      <h1 class="text-center">Etymology</h1>

      <div class="etymology-card">
        <div class="word">
          <h3><span class="prae">prae</span>-</h3>
          <p class="pronunciation">/priː/</p>
        </div>
        <div class="details">
          <p class="definition">
            prefix: earlier than, prior to, before. (used especially in words regarded as Latin or
            relating to Roman antiquity) equivalent to pre-.
          </p>
          <p class="origin">Origin: from Latin prae, meaning 'in front of, before'.</p>
        </div>
      </div>

      <div class="divider"></div>

      <div class="etymology-grid">
        <div class="etymology-card">
          <div class="word">
            <h3><span class="prae">prae</span><span class="lexis">lexis</span></h3>
            <p class="pronunciation">/priːˈlɛksɪs/</p>
          </div>
          <div class="details">
            <p class="definition">
              <span class="lexis">lexis</span>: from Greek λέξις (lexis), meaning 'word', 'speech',
              or 'diction', from λέγω (lego) 'to speak' or 'to choose'.
              <br />
              <br />
            </p>
          </div>
          <div class="meaning">
            <p><em>The word that comes before; think oracles of Delphi.</em></p>
          </div>
        </div>

        <div class="etymology-card">
          <div class="word">
            <h3><span class="prae">prae</span><span class="nexus">nexus</span></h3>
            <p class="pronunciation">/priːˈnɛksəs/</p>
          </div>
          <div class="details">
            <p class="definition">
              <span class="nexus">nexus</span>: mid 17th century: from Latin, 'a binding together',
              from nex- 'bound', from the verb nectere.
            </p>
            <br />
          </div>
          <div class="meaning">
            <p>
              <em>A binding together that comes before</em> - connecting and organizing what exists
              into a unified whole.
            </p>
          </div>
        </div>
      </div>
    </div>

    <div class="values card">
      <h1 class="text-center">Our Values</h1>

      <div class="values-container">
        <div class="value-item">
          <div class="value-icon">
            <img
              src="@/assets/collaborative-learning.gif"
              alt="Collaborative Learning"
              class="value-gif"
            />
          </div>
          <div class="value-content">
            <h3>Collaborative Learning</h3>
            <p>
              We listen first. Learn together. Every voice teaches, every challenge opens new paths
              forward.
            </p>
          </div>
        </div>

        <div class="value-item">
          <div class="value-icon">
            <img
              src="@/assets/creative-craftmanship.gif"
              alt="Creative Craftsmanship"
              class="value-gif"
            />
          </div>
          <div class="value-content">
            <h3>Creative Craftsmanship</h3>
            <p>
              What we build matters. We choose quality over speed, thoughtfulness over ease. Each
              detail serves a purpose.
            </p>
          </div>
        </div>

        <div class="value-item">
          <div class="value-icon">
            <img
              src="@/assets/distributed-leadership.gif"
              alt="Trustworthy Leadership"
              class="value-gif"
            />
          </div>
          <div class="value-content">
            <h3>Distributed Leadership</h3>
            <p>
              Trust is earned through honesty. We speak truth, act with intention, and stand behind
              our work.
            </p>
          </div>
        </div>
      </div>
    </div>

    <div class="quotes">
      <div class="quote card">
        <div class="quote-mark">"</div>
        <p class="quote-text">
          Know all the theories, master all the techniques, but as you touch a human soul be just
          another human soul.
        </p>
        <p class="quote-author">― Carl Gustav Jung</p>
      </div>

      <div class="quote card">
        <div class="quote-mark">"</div>
        <p class="quote-text">Growth is the only evidence of life.</p>
        <p class="quote-author">― John Henry Newman</p>
      </div>

      <div class="quote card">
        <div class="quote-mark">"</div>
        <p class="quote-text">
          Until you make the unconscious conscious, it will direct your life and you will call it
          fate.
        </p>
        <p class="quote-author">― Carl Gustav Jung</p>
      </div>
    </div>

    <div class="ma-section card">
      <div class="ma-content">
        <h2 class="ma-title">間</h2>
        <p class="ma-text">
          In the space between elements, meaning emerges. Each field serves a clear purpose without
          redundancy, creating harmony through intentional absence. This is ma (間) - the art of
          purposeful space, where silence speaks and emptiness holds value.
        </p>
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
import TitleBar from '@/components/TitleBar.vue'
</script>

<style scoped>
.about {
  width: 100%;
  min-height: 100vh;
  margin: 0 auto;
  padding: var(--spacing-lg) var(--spacing-lg) 0;
  display: flex;
  flex-direction: column;
  align-items: center;
  box-sizing: border-box;
  background: linear-gradient(
    to bottom,
    var(--color-background),
    var(--color-background-soft) 70%,
    var(--color-background-soft)
  );
  gap: clamp(var(--spacing-2xl), 5vh, var(--spacing-3xl));
}

.hero {
  width: 100%;
  max-width: 800px;
  min-height: 180px;
  display: flex;
  flex-direction: column;
  justify-content: center;
  opacity: 0;
  animation: fadeIn var(--transition-base) forwards;
}

.hero-content {
  display: flex;
  flex-direction: column;
  gap: var(--spacing-xl);
  align-items: center;
}

.hero-description {
  margin: 0;
  line-height: 1.7;
  font-weight: 300;
}

.hero-tagline {
  margin: 0;
  font-size: var(--text-base);
  color: var(--color-heading);
  opacity: 0.9;
}

.etymology {
  width: 100%;
  max-width: 900px;
  min-height: 240px;
  display: flex;
  flex-direction: column;
  justify-content: center;
  opacity: 0;
  animation: fadeIn var(--transition-base) 0.3s forwards;
}

.etymology h2 {
  font-size: var(--text-xl);
  font-weight: 400;
  margin-bottom: var(--spacing-lg);
  color: var(--color-heading);
  letter-spacing: -0.02em;
}

.etymology-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
  gap: var(--spacing-lg);
  margin-bottom: var(--spacing-md);
}

.etymology-card {
  padding: var(--spacing-md);
  transition: transform var(--transition-base);
}

.etymology-card:hover {
  transform: translateY(-2px);
}

.word {
  display: flex;
  align-items: baseline;
  gap: var(--spacing-md);
}

.word h3 {
  font-size: var(--text-lg);
  font-weight: 400;
  margin: 0;
  letter-spacing: -0.02em;
}

.pronunciation {
  font-size: var(--text-sm);
  color: var(--color-text);
  opacity: 0.6;
  margin: 0;
}

.details {
  display: flex;
  flex-direction: column;
  gap: var(--spacing-sm);
}

.definition {
  font-size: var(--text-sm);
  line-height: 1.7;
  margin: 0;
  color: var(--color-text);
  opacity: 0.8;
}

.origin {
  font-size: var(--text-xs);
  color: var(--color-text);
  opacity: 0.6;
  margin: 0;
}

.prae {
  color: var(--color-blue);
}

.nexus,
.lexis {
  color: var(--color-orange);
  transition: color var(--transition-fast);
}

.etymology-card:hover .nexus,
.etymology-card:hover .lexis {
  color: var(--color-orange-hover);
}

.meaning {
  font-size: var(--text-base);
  line-height: 1.7;
  padding-top: var(--spacing-md);
  border-top: 1px solid var(--color-border);
  color: var(--color-heading);
  font-weight: 300;
  letter-spacing: -0.02em;
}

.values {
  width: 100%;
  max-width: 800px;
  min-height: 320px;
  display: flex;
  flex-direction: column;
  justify-content: center;
  opacity: 0;
  animation: fadeIn var(--transition-base) 0.4s forwards;
}

.values-container {
  display: flex;
  flex-direction: column;
  gap: var(--spacing-2xl);
  align-items: center;
  max-width: 600px;
  margin: 0 auto;
}

.value-item {
  display: flex;
  align-items: flex-start;
  gap: var(--spacing-xl);
  width: 100%;
  padding: var(--spacing-lg) 0;
  position: relative;
  transition: all var(--transition-smooth);
  border-bottom: 1px solid var(--color-border);
}

.value-item:last-child {
  border-bottom: none;
}

.value-item:hover {
  transform: translateY(-2px);
}

.value-icon {
  display: flex;
  align-items: center;
  justify-content: center;
  width: 80px;
  height: 80px;
  border-radius: 50%;
  background: var(--color-background-soft);
  transition: all var(--transition-smooth);
  flex-shrink: 0;
  position: relative;
  overflow: hidden;
}

.value-icon::before {
  content: '';
  position: absolute;
  inset: 0;
  border-radius: 50%;
  background: linear-gradient(135deg, var(--color-blue), var(--color-orange));
  opacity: 0;
  transition: opacity var(--transition-smooth);
}

.value-item:hover .value-icon::before {
  opacity: 0.1;
}

.value-gif {
  width: 48px;
  height: 48px;
  object-fit: contain;
  border-radius: var(--radius-sm);
  transition: all 0.4s cubic-bezier(0.25, 0.46, 0.45, 0.94);
  filter: hue-rotate(200deg) saturate(0.7) brightness(0.55);
  position: relative;
  z-index: 1;
}

.value-item:hover .value-gif {
  transform: scale(1.1);
  filter: hue-rotate(12deg) saturate(1.5) brightness(0.95);
}

.value-content {
  flex: 1;
  display: flex;
  flex-direction: column;
  gap: var(--spacing-md);
  padding-top: var(--spacing-sm);
}

.value-content h3 {
  font-size: var(--text-lg);
  font-weight: 400;
  margin: 0;
  color: var(--color-heading);
  letter-spacing: -0.01em;
  line-height: 1.3;
  transition: color var(--transition-smooth);
}

.value-item:hover .value-content h3 {
  color: var(--color-blue);
}

.value-content p {
  font-size: var(--text-base);
  line-height: 1.8;
  margin: 0;
  color: var(--color-text);
  opacity: 0.8;
  font-weight: 300;
}

.quotes {
  width: 100%;
  max-width: 750px;
  display: flex;
  flex-direction: column;
  gap: var(--spacing-lg);
  padding-bottom: var(--spacing-lg);
}

.quote {
  position: relative;
  min-height: 140px;
  display: flex;
  flex-direction: column;
  justify-content: center;
  opacity: 0;
  animation: fadeIn var(--transition-base) 0.6s forwards;
  transition: all var(--transition-smooth);
  overflow: hidden;
  background: linear-gradient(135deg, var(--color-background), var(--color-background-soft));
  border: 1px solid var(--color-border);
}

.quote:hover {
  transform: translateY(-2px);
  box-shadow:
    0 8px 32px rgba(0, 0, 0, 0.08),
    0 4px 16px rgba(0, 0, 0, 0.04);
  border-color: var(--color-blue);
}

.quote-mark {
  position: absolute;
  top: var(--spacing-md);
  left: var(--spacing-lg);
  font-size: 4rem;
  color: var(--color-blue);
  opacity: 0.15;
  font-family: serif;
  line-height: 1;
  transition: all var(--transition-smooth);
  transform: rotate(-5deg);
}

.quote:hover .quote-mark {
  opacity: 0.25;
  transform: rotate(-5deg) scale(1.1);
  color: var(--color-orange);
}

.quote-text {
  font-size: var(--text-lg);
  line-height: 1.7;
  color: var(--color-heading);
  font-weight: 300;
  margin: 0 0 var(--spacing-md) 0;
  padding: var(--spacing-xl) var(--spacing-xl) 0 var(--spacing-2xl);
  position: relative;
  z-index: 1;
  letter-spacing: -0.01em;
}

.quote-author {
  font-size: var(--text-sm);
  color: var(--color-text);
  opacity: 0.7;
  margin: 0;
  padding: 0 var(--spacing-xl) var(--spacing-xl) var(--spacing-2xl);
  font-style: italic;
  position: relative;
  z-index: 1;
  transition: opacity var(--transition-smooth);
}

.quote:hover .quote-author {
  opacity: 0.9;
}

@keyframes fadeIn {
  from {
    opacity: 0;
    transform: translateY(10px);
  }
  to {
    opacity: 1;
    transform: translateY(0);
  }
}

.ma-section {
  width: 100%;
  max-width: 600px;
  min-height: 180px;
  margin: 0 auto;
  padding: var(--spacing-xl);
  display: flex;
  align-items: center;
  justify-content: center;
  background: linear-gradient(135deg, var(--color-background), var(--color-background-soft));
  border: 1px solid var(--color-border);
  opacity: 0;
  animation: fadeIn var(--transition-base) 0.7s forwards;
  transition: all var(--transition-smooth);
}

.ma-section:hover {
  transform: translateY(-2px);
  border-color: var(--color-blue);
}

.ma-content {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: var(--spacing-lg);
  text-align: center;
}

.ma-title {
  font-size: 3rem;
  font-weight: 300;
  color: var(--color-heading);
  margin: 0;
  letter-spacing: -0.02em;
}

.ma-text {
  font-size: var(--text-base);
  line-height: 1.8;
  color: var(--color-text);
  opacity: 0.8;
  font-weight: 300;
  margin: 0;
  max-width: 500px;
  letter-spacing: -0.01em;
}

@media (max-width: 768px) {
  .about {
    padding: var(--spacing-md) var(--spacing-md) 0;
    gap: var(--spacing-lg);
  }

  .etymology {
    padding: var(--spacing-md);
  }

  .etymology-grid {
    gap: var(--spacing-md);
  }

  .values {
    padding: var(--spacing-md);
  }

  .values-container {
    gap: var(--spacing-lg);
  }

  .value-item {
    flex-direction: column;
    gap: var(--spacing-lg);
    padding: var(--spacing-lg) 0;
    align-items: center;
    text-align: center;
  }

  .value-item:hover {
    transform: translateY(-4px);
  }

  .value-icon {
    width: 64px;
    height: 64px;
  }

  .value-gif {
    width: 40px;
    height: 40px;
  }

  .quotes {
    gap: var(--spacing-md);
    padding-bottom: var(--spacing-md);
  }

  .quote {
    padding: var(--spacing-md);
  }

  .quote-mark {
    font-size: 3rem;
    top: var(--spacing-sm);
    left: var(--spacing-md);
  }

  .quote-text {
    padding: var(--spacing-lg) var(--spacing-md) 0 var(--spacing-lg);
    font-size: var(--text-base);
  }

  .quote-author {
    padding: 0 var(--spacing-md) var(--spacing-lg) var(--spacing-lg);
  }

  .ma-section {
    padding: var(--spacing-lg);
  }

  .ma-title {
    font-size: 2.5rem;
  }

  .ma-text {
    font-size: var(--text-sm);
  }
}
</style>
