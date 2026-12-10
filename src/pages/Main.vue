<script setup>
import Navbar from '@/components/Navbar.vue'
import Profil from '@/components/Profil.vue'
import Skill from '@/components/Skill.vue'
import Project from '@/components/Project.vue'
import Certificate from '@/components/Certificate.vue'
import Contact from '@/components/Contact.vue'
import FooterComp from '@/components/Footer.vue'
</script>

<template>
  <div class="futuristic-shell">
    <div class="cosmic-bg" aria-hidden="true">
      <div class="aurora aurora-1"></div>
      <div class="aurora aurora-2"></div>
      <div class="aurora aurora-3"></div>
    </div>

    <Navbar />
    <main>
      <Profil />
      <Skill />
      <Project />
      <Certificate />
      <Contact />
    </main>
    <FooterComp />
  </div>
</template>
