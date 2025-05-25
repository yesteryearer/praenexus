<template>
  <div class="about">
    <div class="purpose">
      <div class="purpose-content">
        <h1>Purpose Beyond Profit</h1>
        <div class="purpose-accent"></div>
      </div>
    </div>
    
    <div class="hero">
      <h1>Praelexis is home to virtuosos—software engineers, data scientists, and machine learning architects who transform complex challenges into elegant solutions. Our culture thrives on intellectual curiosity and technical mastery.</h1>
    </div>
    
    <div class="etymology">
      <h2>Etymology</h2>
      <div class="etymology-grid">
        <div class="etymology-card">
          <div class="word">
            <h3><span class="prae">prae</span>-</h3>
            <p class="pronunciation">/priː/</p>
          </div>
          <div class="details">
            <p class="definition">prefix: (used especially in words regarded as Latin or relating to Roman antiquity) equivalent to pre-.</p>
            <p class="origin">Origin: from Latin.</p>
          </div>
        </div>

        <div class="etymology-card">
          <div class="word">
            <h3><span class="nexus">nexus</span></h3>
          </div>
          <div class="details">
            <p class="definition">mid 17th century: from Latin, 'a binding together', from nex- 'bound', from the verb nectere.</p>
          </div>
        </div>
      </div>

      <div class="meaning">
        <p><em>A binding together that comes before</em> - connecting and organizing what exists into a unified whole.</p>
      </div>
    </div>

    <div class="quotes">
      <div class="quote">
        <p class="quote-text">"Know all the theories, master all the techniques, but as you touch a human soul be just another human soul."</p>
        <p class="quote-author">― C.G. Jung</p>
      </div>
      <div class="quote">
        <p class="quote-text">"Growth is the only evidence of life"</p>
        <p class="quote-author">― John Henry Newman</p>
      </div>
    </div>
  </div>
</template>

<style>
.about {
  width: 100%;
  min-height: 100vh;
  margin: 0 auto;
  padding: 4vh 2rem 6vh;
  display: flex;
  flex-direction: column;
  align-items: center;
  max-width: 700px;
  box-sizing: border-box;
}

.purpose {
  margin-bottom: 6vh;
  width: 100%;
  display: flex;
  justify-content: center;
  position: relative;
  flex-shrink: 0;
}

.purpose-content {
  position: relative;
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 2vh;
}

.purpose h1 {
  font-size: clamp(1.5rem, 4vw, 2.5rem);
  font-weight: 300;
  color: var(--color-heading);
  text-align: center;
  letter-spacing: 0.02em;
  margin: 0;
  position: relative;
  z-index: 2;
}

.purpose-accent {
  width: clamp(40px, 8vw, 60px);
  height: 1px;
  background: linear-gradient(90deg, 
    rgba(20, 73, 131, 0.8) 0%, 
    rgba(204, 88, 40, 0.8) 100%);
  position: relative;
  opacity: 0.6;
}

.purpose-accent::before {
  content: '';
  position: absolute;
  top: -2px;
  left: 50%;
  transform: translateX(-50%);
  width: 4px;
  height: 4px;
  border-radius: 50%;
  background: rgba(20, 73, 131, 0.4);
}

.purpose-accent::after {
  content: '';
  position: absolute;
  top: -1px;
  right: -8px;
  width: 2px;
  height: 2px;
  border-radius: 50%;
  background: rgba(204, 88, 40, 0.3);
}

.hero {
  margin-bottom: 6vh;
  width: 100%;
  flex-shrink: 0;
}

.hero h1 {
  font-size: clamp(1rem, 2.5vw, 1.25rem);
  line-height: 1.6;
  font-weight: 350;
  color: var(--color-heading);
  max-width: 650px;
  margin: 0 auto;
  text-align: left;
  letter-spacing: -0.01em;
}

.etymology {
  background: var(--color-background-soft);
  border-radius: 12px;
  padding: clamp(2rem, 4vh, 3rem);
  margin-bottom: 6vh;
  width: 100%;
  box-shadow: 0 1px 3px rgba(0,0,0,0.02);
  flex-shrink: 0;
}

.etymology h2 {
  font-size: clamp(1.2rem, 3vw, 1.5rem);
  font-weight: 450;
  margin-bottom: 3vh;
  color: var(--color-heading);
  letter-spacing: -0.01em;
}

.etymology-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
  gap: clamp(2rem, 5vh, 4rem);
  margin-bottom: 3vh;
}

.etymology-card {
  display: flex;
  flex-direction: column;
  gap: 1rem;
}

.word {
  display: flex;
  align-items: baseline;
  gap: 0.75rem;
}

.word h3 {
  font-size: clamp(1.1rem, 2.5vw, 1.4rem);
  font-weight: 450;
  margin: 0;
  letter-spacing: -0.01em;
}

.pronunciation {
  font-size: clamp(0.8rem, 2vw, 0.95rem);
  color: var(--color-text);
  opacity: 0.7;
  margin: 0;
}

.details {
  display: flex;
  flex-direction: column;
  gap: 0.5rem;
}

.definition {
  font-size: clamp(0.8rem, 2vw, 0.95rem);
  line-height: 1.5;
  margin: 0;
  color: var(--color-text);
  opacity: 0.9;
}

.origin {
  font-size: clamp(0.75rem, 1.8vw, 0.85rem);
  color: var(--color-text);
  opacity: 0.7;
  margin: 0;
}

.prae {
  color: rgb(20, 73, 131);
  font-weight: 450;
}

.nexus {
  color: rgb(204,88,40);
  font-weight: 450;
}

.meaning {
  font-size: clamp(0.9rem, 2.2vw, 1.1rem);
  line-height: 1.6;
  padding-top: 2vh;
  border-top: 1px solid var(--color-border);
  color: var(--color-heading);
  font-weight: 350;
  letter-spacing: -0.01em;
}

.quotes {
  width: 100%;
  display: flex;
  flex-direction: column;
  gap: 4vh;
  flex-shrink: 0;
}

.quote {
  background: var(--color-background-soft);
  border-radius: 12px;
  padding: clamp(2rem, 4vh, 3rem);
  position: relative;
  box-shadow: 0 1px 3px rgba(0,0,0,0.02);
}

.quote::before {
  content: '"';
  position: absolute;
  top: 1.5rem;
  left: 2rem;
  font-size: clamp(2.5rem, 6vw, 4rem);
  color: var(--color-text);
  opacity: 0.1;
  font-family: serif;
}

.quote-text {
  font-size: clamp(0.9rem, 2.2vw, 1.2rem);
  line-height: 1.6;
  color: var(--color-heading);
  font-weight: 350;
  margin: 0 0 1.5rem 0;
  padding-left: 1.5rem;
}

.quote-author {
  font-size: clamp(0.8rem, 2vw, 0.95rem);
  color: var(--color-text);
  opacity: 0.8;
  margin: 0 0 0 1.5rem;
  font-style: italic;
}

@media (max-width: 768px) {
  .about {
    padding: 3vh 1.5rem 5vh;
  }

  .purpose {
    margin-bottom: 4vh;
  }

  .hero {
    margin-bottom: 4vh;
  }

  .etymology {
    margin-bottom: 4vh;
  }

  .etymology-grid {
    grid-template-columns: 1fr;
    gap: 2rem;
  }

  .quotes {
    gap: 3vh;
  }
}

@media (max-width: 480px) {
  .about {
    padding: 2vh 1rem 4vh;
  }

  .purpose {
    margin-bottom: 3vh;
  }

  .hero {
    margin-bottom: 3vh;
  }

  .etymology {
    margin-bottom: 3vh;
  }

  .quotes {
    gap: 2vh;
  }
}
</style>
