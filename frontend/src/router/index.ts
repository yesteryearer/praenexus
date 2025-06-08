import { createRouter, createWebHistory } from 'vue-router'
import { authService } from '@/services/AuthenticationService'

const router = createRouter({
  history: createWebHistory(import.meta.env.BASE_URL),
  scrollBehavior(to, from, savedPosition) {
    if (savedPosition) {
      return savedPosition
    } else {
      return { top: 0 }
    }
  },
  routes: [
    {
      path: '/',
      name: 'home',
      component: () => import('../views/HomeView.vue'),
      meta: { requiresAuth: true },
    },
    {
      path: '/login',
      name: 'login',
      component: () => import('../views/LoginView.vue'),
    },
    {
      path: '/about',
      name: 'about',
      component: () => import('../views/AboutView.vue'),
    },
    {
      path: '/craftspeople',
      name: 'craftspeople',
      component: () => import('../views/CraftspeopleView.vue'),
      meta: { requiresAuth: true },
    },
    {
      path: '/teams',
      name: 'teams',
      component: () => import('../views/TeamsView.vue'),
      meta: { requiresAuth: true },
    },
    {
      path: '/projects',
      name: 'projects',
      component: () => import('../views/ProjectsView.vue'),
      meta: { requiresAuth: true },
    },
    {
      path: '/clients',
      name: 'clients',
      component: () => import('../views/ClientsView.vue'),
      meta: { requiresAuth: true },
    },
    {
      path: '/metadata',
      name: 'metadata',
      component: () => import('../views/MetadataView.vue'),
      meta: { requiresAuth: true },
    },
    {
      path: '/support',
      name: 'support',
      component: () => import('../views/SupportView.vue'),
      meta: { requiresAuth: true },
    },
  ],
})

router.beforeEach((to, from, next) => {
  console.log('Navigation started:', {
    to: to.path,
    from: from.path,
    requiresAuth: to.meta.requiresAuth,
  })

  const isAuthenticated = authService.isUserAuthenticated()
  console.log('Authentication state:', { isAuthenticated })

  if (to.meta.requiresAuth && !isAuthenticated) {
    console.log('Redirecting to login: Authentication required but user not authenticated')
    next('/login')
  } else if (to.path === '/login' && isAuthenticated) {
    console.log('Redirecting to home: User already authenticated')
    next('/home')
  } else {
    console.log('Proceeding with navigation')
    next()
  }
})

export default router
