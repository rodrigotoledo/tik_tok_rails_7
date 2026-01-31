// app/javascript/controllers/video_player_controller.js
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["video", "playButton", "soundButton"]

  connect() {
    this.video = this.videoTarget
    this.isPlaying = false
    this.isMuted = true

    // Configurar vídeo
    this.video.muted = true
    this.video.playsInline = true

    // Intersection Observer para autoplay
    this.observer = new IntersectionObserver(
      (entries) => this.handleIntersection(entries),
      { threshold: 0.5 }
    )
    this.observer.observe(this.video)
  }

  disconnect() {
    this.observer?.disconnect()
    this.video.pause()
  }

  handleIntersection(entries) {
    entries.forEach(entry => {
      if (entry.isIntersecting) {
        this.play()
      } else {
        this.pause()
      }
    })
  }

  togglePlay() {
    if (this.isPlaying) {
      this.pause()
    } else {
      this.play()
    }
  }

  play() {
    this.video.play().then(() => {
      this.isPlaying = true
      this.playButtonTarget?.classList.add('hidden')
    }).catch(e => console.log("Auto-play prevented:", e))
  }

  pause() {
    this.video.pause()
    this.isPlaying = false
    this.playButtonTarget?.classList.remove('hidden')
  }

  toggleSound() {
    this.isMuted = !this.isMuted
    this.video.muted = this.isMuted

    if (this.isMuted) {
      this.soundButtonTarget.innerHTML = `
        <svg class="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="1.5"
                d="M15.536 8.464a5 5 0 010 7.072M12 6l-3 3m3-3v12m0-12l3 3m-3-3l-3 3"/>
        </svg>
      `
    } else {
      this.soundButtonTarget.innerHTML = `
        <svg class="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
          <path stroke-linecap="round" stroke-linejoin="round" stroke-width="1.5"
                d="M5.586 15H4a1 1 0 01-1-1v-4a1 1 0 011-1h1.586l4.707-4.707C10.923 3.663 12 4.109 12 5v14c0 .891-1.077 1.337-1.707.707L5.586 15z"/>
        </svg>
      `
    }
  }

  doubleTapLike(event) {
    // Implementar like com duplo toque
    const rect = this.video.getBoundingClientRect()
    const x = event.clientX - rect.left
    const y = event.clientY - rect.top

    // Mostrar coração animado
    this.showHeart(x, y)

    // Dar like
    this.likeVideo()
  }

  showHeart(x, y) {
    const heart = document.createElement('div')
    heart.innerHTML = `
      <svg class="w-20 h-20 text-[#FF0050]" fill="currentColor" viewBox="0 0 24 24">
        <path d="M12 21.35l-1.45-1.32C5.4 15.36 2 12.28 2 8.5 2 5.42 4.42 3 7.5 3c1.74 0 3.41.81 4.5 2.09C13.09 3.81 14.76 3 16.5 3 19.58 3 22 5.42 22 8.5c0 3.78-3.4 6.86-8.55 11.54L12 21.35z"/>
      </svg>
    `
    heart.className = 'absolute pointer-events-none animate-ping'
    heart.style.left = `${x - 40}px`
    heart.style.top = `${y - 40}px`

    this.element.appendChild(heart)
    setTimeout(() => heart.remove(), 1000)
  }

  likeVideo() {
    // Implementar like via fetch
    fetch(`/videos/${this.data.get('videoId')}/like`, {
      method: 'POST',
      headers: {
        'X-CSRF-Token': document.querySelector('meta[name="csrf-token"]').content,
        'Accept': 'text/vnd.turbo-stream.html'
      }
    })
  }
}
