<script setup>
import { watch } from 'vue'
import { RouterView, useRoute } from 'vue-router'
import { Analytics } from '@vercel/analytics/vue'

const route = useRoute()

watch(
  () => route.path,
  (path) => {
    const isAdmin = path.startsWith('/admin') || path === '/login'
    document.documentElement.classList.toggle('portfolio-theme', !isAdmin)
  },
  { immediate: true }
)
</script>

<template>
  <Analytics />
  <RouterView />
</template>

<style scoped></style>
