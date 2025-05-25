<template>
  <div class="about">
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
  </div>
</template>

<style>
.about {
  width: 100%;
  margin: 0 auto;
  padding: 0 2rem;
  display: flex;
  flex-direction: column;
  align-items: center;
  max-width: 700px;
}

.hero {
  margin-bottom: 3rem;
  width: 100%;
}

.hero h1 {
  font-size: 1.5rem;
  line-height: 1.7;
  font-weight: 400;
  color: var(--color-heading);
  max-width: 650px;
  margin: 0 auto;
  text-align: left;
}

.etymology {
  background: var(--color-background-soft);
  border-radius: 16px;
  padding: 2.5rem;
  margin-bottom: 2rem;
  width: 100%;
  box-shadow: 0 2px 8px rgba(0,0,0,0.03);
}

.etymology h2 {
  font-size: 2rem;
  font-weight: 600;
  margin-bottom: 2.5rem;
  color: var(--color-heading);
}

.etymology-grid {
  display: grid;
  grid-template-columns: repeat(2, 1fr);
  gap: 3rem;
  margin-bottom: 3rem;
}

.etymology-card {
  display: flex;
  flex-direction: column;
  gap: 1rem;
}

.word {
  display: flex;
  align-items: baseline;
  gap: 1rem;
}

.word h3 {
  font-size: 1.8rem;
  font-weight: 500;
  margin: 0;
}

.pronunciation {
  font-size: 1.1rem;
  color: var(--color-text);
  opacity: 0.8;
  margin: 0;
}

.details {
  display: flex;
  flex-direction: column;
  gap: 0.5rem;
}

.definition {
  font-size: 1.1rem;
  line-height: 1.5;
  margin: 0;
}

.origin {
  font-size: 0.9rem;
  color: var(--color-text);
  opacity: 0.8;
  margin: 0;
}

.prae {
  color: rgb(20, 73, 131);
  font-weight: 600;
}

.nexus {
  color: rgb(204,88,40);
  font-weight: 600;
}

.meaning {
  font-size: 1.2rem;
  line-height: 1.6;
  padding-top: 2rem;
  border-top: 1px solid var(--color-border);
  color: var(--color-heading);
}

@media (max-width: 1200px) {
  .about {
    padding: 0 2rem;
  }

  .hero h1 {
    font-size: 2.4rem;
  }

  .etymology {
    padding: 2.5rem;
  }
}

@media (max-width: 768px) {
  .about {
    padding: 0 1.5rem;
  }

  .hero {
    margin-bottom: 2rem;
  }

  .hero h1 {
    font-size: 1.8rem;
  }

  .etymology {
    padding: 1.5rem;
  }

  .etymology h2 {
    font-size: 1.8rem;
    margin-bottom: 2rem;
  }

  .etymology-grid {
    grid-template-columns: 1fr;
    gap: 2rem;
  }

  .word h3 {
    font-size: 1.6rem;
  }

  .meaning {
    font-size: 1.1rem;
    padding-top: 1.5rem;
  }
}
</style>
