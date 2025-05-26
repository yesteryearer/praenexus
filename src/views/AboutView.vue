<template>
  <div class="about">
    <TitleBar title="Purpose Beyond Profit" subtitle="Ethos" />

    <div class="hero">
      <h1>
        Praelexis is home to virtuosos—software engineers, data scientists, and machine learning
        architects who transform complex challenges into elegant solutions. Our culture thrives on
        intellectual curiosity and technical mastery.
      </h1>
    </div>

    <div class="etymology">
      <h2>Etymology</h2>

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

    <div class="quotes">
      <div class="quote">
        <p class="quote-text">
          "Know all the theories, master all the techniques, but as you touch a human soul be just
          another human soul."
        </p>
        <p class="quote-author">― C.G. Jung</p>
      </div>
      <div class="quote">
        <p class="quote-text">"Growth is the only evidence of life"</p>
        <p class="quote-author">― John Henry Newman</p>
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
import TitleBar from '@/components/TitleBar.vue'
</script>

<style>
.about {
  width: 100%;
  min-height: 100vh;
  margin: 0 auto;
  padding: 6vh 2rem 8vh;
  display: flex;
  flex-direction: column;
  align-items: center;
  max-width: 800px;
  box-sizing: border-box;
  background: linear-gradient(to bottom, var(--color-background), var(--color-background-soft));
}

.hero {
  margin-bottom: 8vh;
  width: 100%;
  flex-shrink: 0;
  opacity: 0;
  animation: fadeIn 1s ease-out forwards;
}

.hero h1 {
  font-size: clamp(1.1rem, 2.5vw, 1.35rem);
  line-height: 1.8;
  font-weight: 300;
  color: var(--color-heading);
  max-width: 700px;
  margin: 0 auto;
  text-align: left;
  letter-spacing: -0.02em;
}

.etymology {
  background: var(--color-background);
  border-radius: 16px;
  padding: clamp(2.5rem, 5vh, 4rem);
  margin-bottom: 8vh;
  width: 100%;
  box-shadow: 0 4px 24px rgba(0, 0, 0, 0.03);
  flex-shrink: 0;
  opacity: 0;
  animation: fadeIn 1s ease-out 0.3s forwards;
  border: 1px solid var(--color-border);
}

.etymology h2 {
  font-size: clamp(1.3rem, 3vw, 1.6rem);
  font-weight: 400;
  margin-bottom: 4vh;
  color: var(--color-heading);
  letter-spacing: -0.02em;
}

.etymology-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
  gap: clamp(2.5rem, 6vh, 5rem);
  margin-bottom: 4vh;
}

.etymology-card {
  display: flex;
  flex-direction: column;
  gap: 1.5rem;
  transition: transform 0.3s ease;
}

.etymology-card:hover {
  transform: translateY(-2px);
}

.word {
  display: flex;
  align-items: baseline;
  gap: 1rem;
}

.word h3 {
  font-size: clamp(1.2rem, 2.5vw, 1.5rem);
  font-weight: 400;
  margin: 0;
  letter-spacing: -0.02em;
}

.pronunciation {
  font-size: clamp(0.85rem, 2vw, 1rem);
  color: var(--color-text);
  opacity: 0.6;
  margin: 0;
}

.details {
  display: flex;
  flex-direction: column;
  gap: 0.75rem;
}

.definition {
  font-size: clamp(0.85rem, 2vw, 1rem);
  line-height: 1.7;
  margin: 0;
  color: var(--color-text);
  opacity: 0.8;
}

.origin {
  font-size: clamp(0.8rem, 1.8vw, 0.9rem);
  color: var(--color-text);
  opacity: 0.6;
  margin: 0;
}

.prae {
  color: rgb(20, 73, 131);
  font-weight: 400;
}

.nexus {
  color: rgb(204, 88, 40);
  font-weight: 400;
}

.lexis {
  color: rgb(204, 88, 40);
  font-weight: 400;
}

.meaning {
  font-size: clamp(0.95rem, 2.2vw, 1.15rem);
  line-height: 1.7;
  padding-top: 3vh;
  border-top: 1px solid var(--color-border);
  color: var(--color-heading);
  font-weight: 300;
  letter-spacing: -0.02em;
}

.quotes {
  width: 100%;
  display: flex;
  flex-direction: column;
  gap: 5vh;
  flex-shrink: 0;
}

.quote {
  background: var(--color-background);
  border-radius: 16px;
  padding: clamp(2.5rem, 5vh, 4rem);
  position: relative;
  box-shadow: 0 4px 24px rgba(0, 0, 0, 0.03);
  border: 1px solid var(--color-border);
  opacity: 0;
  animation: fadeIn 1s ease-out 0.6s forwards;
  transition: transform 0.3s ease;
}

.quote:hover {
  transform: translateY(-2px);
}

.quote::before {
  content: '"';
  position: absolute;
  top: 2rem;
  left: 2.5rem;
  font-size: clamp(3rem, 7vw, 5rem);
  color: var(--color-text);
  opacity: 0.08;
  font-family: serif;
}

.quote-text {
  font-size: clamp(0.95rem, 2.2vw, 1.25rem);
  line-height: 1.7;
  color: var(--color-heading);
  font-weight: 300;
  margin: 0 0 2rem 0;
  padding-left: 2rem;
}

.quote-author {
  font-size: clamp(0.85rem, 2vw, 1rem);
  color: var(--color-text);
  opacity: 0.7;
  margin: 0 0 0 2rem;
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
    padding: 4vh 1.5rem 6vh;
  }

  .hero {
    margin-bottom: 6vh;
  }

  .etymology {
    margin-bottom: 6vh;
    padding: 2rem;
  }

  .etymology-grid {
    gap: 2rem;
  }

  .quotes {
    gap: 4vh;
  }

  .quote {
    padding: 2rem;
  }
}
</style>
