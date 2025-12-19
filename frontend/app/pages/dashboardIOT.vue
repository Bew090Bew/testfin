<script setup>
import { ref, onMounted, onUnmounted, computed } from 'vue'
import mqtt from 'mqtt'
import { Chart } from 'chart.js/auto'

/* ====== Nuxt: client only ====== */
definePageMeta({
  layout: 'default',
})

/* ====== state ====== */
const temp = ref('--')
const status = ref('OFFLINE')
const alertText = ref('No Alert')
const rows = ref([])

const chartRef = ref(null)
let chart = null
let client = null

const MAX_POINTS = 20

const statusClass = computed(() => {
  if (status.value.includes('ONLINE')) return 'text-success'
  if (status.value.includes('RECONNECTING')) return 'text-warning'
  return 'text-error'
})

/* ====== mounted ====== */
onMounted(() => {
  /* MQTT connect */
  client = mqtt.connect('ws://192.168.10.10:9001', {
    username: 'esp32user',
    password: '1234',
    reconnectPeriod: 3000,
  })

  /* Chart init */
  chart = new Chart(chartRef.value, {
    type: 'line',
    data: {
      labels: [],
      datasets: [
        {
          label: 'Temperature (°C)',
          data: [],
          borderColor: '#3b82f6',
          backgroundColor: 'rgba(59,130,246,0.2)',
          tension: 0.3,
        },
      ],
    },
    options: {
      responsive: true,
      animation: false,
      scales: {
        y: {
          beginAtZero: false
        }
      }
    }
  })

  /* MQTT events */
  client.on('connect', () => {
    status.value = 'ONLINE'
    client.subscribe('vecskill/sensor')
  })

  client.on('reconnect', () => {
    status.value = 'RECONNECTING'
  })

  client.on('offline', () => {
    status.value = 'OFFLINE'
  })

  client.on('error', (err) => {
    console.error('MQTT error:', err)
    status.value = 'ERROR'
  })

  client.on('message', (_, message) => {
    try {
      const d = JSON.parse(message.toString())

      temp.value = `${d.temp} °C`

      /* chart */
      chart.data.labels.push(new Date().toLocaleTimeString())
      chart.data.datasets[0].data.push(d.temp)

      if (chart.data.labels.length > MAX_POINTS) {
        chart.data.labels.shift()
        chart.data.datasets[0].data.shift()
      }

      chart.update()

      /* table */
      rows.value.unshift({
        time: new Date().toLocaleString(),
        t: d.temp,
        p: d.press,
        a: d.alt,
      })

      if (rows.value.length > 20) {
        rows.value.pop()
      }

      /* alert */
      alertText.value = d.temp > 35 ? 'High Temperature!' : 'Normal'

    } catch (e) {
      console.error('Invalid JSON:', e)
    }
  })
})

/* ====== cleanup ====== */
onUnmounted(() => {
  if (client) client.end()
  if (chart) chart.destroy()
})
</script>

<template>
  <div class="p-6 bg-base-200 min-h-screen">
    <h1 class="text-2xl font-bold mb-4">ESP32 Web Dashboard</h1>

    <div class="grid grid-cols-1 md:grid-cols-2 gap-4">

      <!-- Temperature -->
      <div class="card bg-base-100 shadow">
        <div class="card-body">
          <h2 class="card-title">Temperature</h2>
          <p class="text-4xl font-bold text-primary">
            {{ temp }}
          </p>
        </div>
      </div>

      <!-- Status -->
      <div class="card bg-base-100 shadow">
        <div class="card-body">
          <h2 class="card-title">Status</h2>
          <p class="text-2xl"><span :class="statusClass">{{ status }}</span></p>
        </div>
      </div>

      <!-- Chart -->
      <div class="card bg-base-100 shadow md:col-span-2">
        <div class="card-body">
          <canvas ref="chartRef"></canvas>
        </div>
      </div>

      <!-- Alert -->
      <div class="card bg-base-100 shadow md:col-span-2">
        <div class="card-body">
          <h2 class="card-title">Alert</h2>
          <p
            class="font-bold"
            :class="alertText.includes('High') ? 'text-error' : 'text-success'"
          >
            {{ alertText }}
          </p>
        </div>
      </div>

    </div>
  </div>
</template>
