<template>
  <div class="about">
    <TitleBar title="Purpose Beyond Profit" subtitle="Ethos" />

    <div class="hero">
      <h1>
        Praelexis is home to virtuosos—software engineers, data scientists, and machine learning
        architects who transform complex challenges into elegant solutions. Our culture thrives on
        intellectual curiosity and technical mastery.
        <br />
        <br />
        <div class="text-center">
          <em>Praelexis crafts responsible AI for a sustainable future.</em>
        </div>
      </h1>
    </div>

    <div class="etymology card">
      <h2 class="text-center">Etymology</h2>

      <div class="etymology-card">
        <div class="word">
          <h3><span class="prae">prae</span>-</h3>
          <p class="pronunciation">/priː/</p>
        </div>
        <div class="details">
          <p class="definition">
            prefix: (used especially in words regarded as Latin or relating to Roman antiquity)
            equivalent to pre-.
          </p>
          <p class="origin">Origin: from Latin.</p>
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
            </p>
          </div>
          <div class="meaning">
            <p><em>The word that comes before; oracles of Delphi.</em></p>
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

    <div class="values">
      <div class="values-header">
        <h2>Our Values</h2>
        <div class="divider"></div>
      </div>

      <div class="values-container">
        <div class="value-card card">
          <img
            src="@/assets/collaborative-learning.gif"
            alt="Collaborative Learning"
            class="value-gif"
          />
          <div class="value-content">
            <h3>Collaborative Learning</h3>
            <div class="divider"></div>
            <p>
              We listen first. Learn together. Every voice teaches, every challenge opens new paths
              forward.
            </p>
          </div>
        </div>

        <div class="value-card card">
          <img
            src="@/assets/createive-craftmanship.gif"
            alt="Creative Craftsmanship"
            class="value-gif"
          />
          <div class="value-content">
            <h3>Creative Craftsmanship</h3>
            <div class="divider"></div>
            <p>
              What we build matters. We choose quality over speed, thoughtfulness over ease. Each
              detail serves a purpose.
            </p>
          </div>
        </div>

        <div class="value-card card">
          <img
            src="@/assets/distributed-leadership.gif"
            alt="Trustworthy Leadership"
            class="value-gif"
          />
          <div class="value-content">
            <h3>Distributed Leadership</h3>
            <div class="divider"></div>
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
        <p class="quote-text">
          "Know all the theories, master all the techniques, but as you touch a human soul be just
          another human soul."
        </p>
        <p class="quote-author">― C.G. Jung</p>
      </div>
      <div class="quote card">
        <p class="quote-text">"Growth is the only evidence of life"</p>
        <p class="quote-author">― John Henry Newman</p>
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
  padding: var(--spacing-xxl) var(--spacing-lg) var(--spacing-xxl);
  display: flex;
  flex-direction: column;
  align-items: center;
  max-width: 800px;
  box-sizing: border-box;
  background: linear-gradient(to bottom, var(--color-background), var(--color-background-soft));
}

.hero {
  margin-bottom: var(--spacing-xxl);
  width: 100%;
  opacity: 0;
  animation: fadeIn var(--transition-base) forwards;
}

.hero h1 {
  font-size: var(--text-lg);
  line-height: 1.8;
  font-weight: 300;
  color: var(--color-heading);
  max-width: 700px;
  margin: 0 auto;
  text-align: left;
  letter-spacing: -0.02em;
}

.etymology {
  margin-bottom: var(--spacing-xxl);
  width: 100%;
  opacity: 0;
  animation: fadeIn var(--transition-base) 0.3s forwards;
}

.etymology h2 {
  font-size: var(--text-xl);
  font-weight: 400;
  margin-bottom: var(--spacing-xl);
  color: var(--color-heading);
  letter-spacing: -0.02em;
}

.etymology-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
  gap: var(--spacing-xl);
  margin-bottom: var(--spacing-lg);
}

.etymology-card {
  padding: var(--spacing-lg);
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
  margin-bottom: var(--spacing-xxl);
  opacity: 0;
  animation: fadeIn var(--transition-base) 0.4s forwards;
}

.values-header {
  display: flex;
  flex-direction: column;
  align-items: center;
  margin-bottom: var(--spacing-xxl);
}

.values-header h2 {
  font-size: var(--text-xl);
  font-weight: 300;
  color: var(--color-heading);
  letter-spacing: 0.1em;
  margin: 0 0 var(--spacing-lg) 0;
  text-transform: uppercase;
}

.values-container {
  display: flex;
  flex-direction: column;
  gap: 0;
  align-items: center;
}

.value-card {
  display: flex;
  align-items: flex-start;
  gap: var(--spacing-xl);
  padding: var(--spacing-lg) 0;
  position: relative;
  transition: all var(--transition-base);
  max-width: 600px;
}

.value-card:hover {
  transform: translateX(var(--spacing-md));
}

.value-gif {
  width: 64px;
  height: 64px;
  object-fit: contain;
  border-radius: var(--radius-lg);
  margin-right: var(--spacing-lg);
  margin-left: var(--spacing-sm);
  align-self: flex-start;
  transition: all var(--transition-base);
  background: transparent;
  box-shadow: none;
  filter: hue-rotate(200deg) saturate(0.7) brightness(0.55);
}

.value-card:hover .value-gif {
  transform: scale(1.04);
  filter: hue-rotate(30deg) saturate(1.3) brightness(1.1);
}

.value-content {
  flex: 1;
  display: flex;
  flex-direction: column;
  gap: var(--spacing-lg);
}

.value-content h3 {
  font-size: var(--text-lg);
  font-weight: 400;
  margin: 0;
  color: var(--color-heading);
  letter-spacing: -0.01em;
  line-height: 1.3;
}

.value-content p {
  font-size: var(--text-base);
  line-height: 1.8;
  margin: 0;
  color: var(--color-text);
  opacity: 0.8;
  max-width: 400px;
}

.quotes {
  width: 100%;
  display: flex;
  flex-direction: column;
  gap: var(--spacing-xl);
}

.quote {
  position: relative;
  opacity: 0;
  animation: fadeIn var(--transition-base) 0.6s forwards;
  transition: transform var(--transition-base);
}

.quote:hover {
  transform: translateY(-2px);
}

.quote::before {
  content: '"';
  position: absolute;
  top: var(--spacing-lg);
  left: var(--spacing-xl);
  font-size: var(--text-4xl);
  color: var(--color-text);
  opacity: 0.08;
  font-family: serif;
}

.quote-text {
  font-size: var(--text-lg);
  line-height: 1.7;
  color: var(--color-heading);
  font-weight: 300;
  margin: 0 0 var(--spacing-lg) 0;
  padding-left: var(--spacing-lg);
}

.quote-author {
  font-size: var(--text-sm);
  color: var(--color-text);
  opacity: 0.7;
  margin: 0 0 0 var(--spacing-lg);
  font-style: italic;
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

@media (max-width: 768px) {
  .about {
    padding: var(--spacing-xl) var(--spacing-md) var(--spacing-xl);
  }

  .hero {
    margin-bottom: var(--spacing-xl);
  }

  .etymology {
    margin-bottom: var(--spacing-xl);
    padding: var(--spacing-lg);
  }

  .etymology-grid {
    gap: var(--spacing-lg);
  }

  .values {
    margin-bottom: var(--spacing-xl);
  }

  .values-header {
    margin-bottom: var(--spacing-xl);
  }

  .value-card {
    flex-direction: column;
    gap: var(--spacing-lg);
    padding: var(--spacing-md) 0;
    align-items: center;
    text-align: center;
  }

  .value-card:hover {
    transform: translateY(-0.5rem);
  }

  .value-gif {
    width: 48px;
    height: 48px;
    margin: 0 0 var(--spacing-md) 0;
    align-self: center;
  }

  .quotes {
    gap: var(--spacing-lg);
  }

  .quote {
    padding: var(--spacing-lg);
  }
}
</style>
