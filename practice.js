const dialog = document.querySelector('dialog')
document.querySelector('#android').onclick = () => {
  dialog.returnValue = ''
  dialog.showModal()
}
dialog.onclose = () => {
  if (dialog.returnValue === 'try') location.hash = 'explore'
  if (dialog.returnValue === 'help') location.hash = 'android-help'
}

const notes = 'C D♭ D E♭ E F G♭ G A♭ A B♭ B'.split(' ')
const patterns = {
  Major: [0,2,4,5,7,9,11],
  Minor: [0,2,3,5,7,8,10],
  'Major pentatonic': [0,2,4,7,9],
  'Minor pentatonic': [0,3,5,7,10],
  Dorian: [0,2,3,5,7,9,10],
  Mixolydian: [0,2,4,5,7,9,10]
}
const key = document.querySelector('#key')
const scale = document.querySelector('#scale')
const play = document.querySelector('#play')
const neck = document.querySelector('#neck')
notes.forEach((name, i) => key.add(new Option(name, i)))
Object.keys(patterns).forEach(name => scale.add(new Option(name,name)))

let audio, timer
function sound(midi) {
  audio ??= new AudioContext()
  if (audio.state === 'suspended') audio.resume()
  const now = audio.currentTime
  const tone = audio.createOscillator()
  const gain = audio.createGain()
  tone.type = 'triangle'
  tone.frequency.value = 440 * 2 ** ((midi - 69) / 12)
  gain.gain.setValueAtTime(0, now)
  gain.gain.linearRampToValueAtTime(.24, now + .008)
  gain.gain.exponentialRampToValueAtTime(.0001, now + 1)
  tone.connect(gain).connect(audio.destination)
  tone.start()
  tone.stop(now + 1)
  neck.querySelectorAll('button').forEach(b => b.classList.toggle('active', +b.dataset.pitch === midi))
}

function stop() {
  clearTimeout(timer)
  timer = null
  play.textContent = 'Play scale'
  play.classList.remove('busy')
  neck.querySelectorAll('.active').forEach(b => b.classList.remove('active'))
}

play.onclick = () => {
  if (play.classList.contains("busy")) return stop()
  stop()
  play.textContent = 'Stop'
  play.classList.add('busy')
  const run = [...patterns[scale.value],12]
  function next() {
    if (!run.length) return stop()
    sound(48 + Number(key.value) + run.shift())
    timer = setTimeout(next, 480)
  }
  next()
}

function draw() {
  stop()
  neck.replaceChildren()
  const root = Number(key.value)
  // Spell the scale by degree so, for example, G-flat major includes C-flat.
  const letters = 'CDEFGAB'
  const degrees = scale.value === 'Major pentatonic' ? [0,1,2,4,5]
    : scale.value === 'Minor pentatonic' ? [0,2,3,4,6] : [0,1,2,3,4,5,6]
  const names = {}
  patterns[scale.value].forEach((step, i) => {
    const letter = letters[(letters.indexOf(notes[root][0]) + degrees[i]) % 7]
    const pitchClass = (root + step) % 12
    const offset = (pitchClass - notes.indexOf(letter) + 12) % 12
    names[pitchClass] = letter + (offset > 6 ? '♭'.repeat(12-offset) : '♯'.repeat(offset))
  })
  const tuning = [64,59,55,50,45,40]
  tuning.forEach((open, i) => {
    for (let fret = 0; fret <= 12; fret++) {
      const cell = document.createElement('div')
      cell.className = 'cell'
      cell.style.setProperty('--weight', (1+i*.35)+'px')
      const pitch = open + fret
      const interval = (pitch-root)%12
      if (patterns[scale.value].includes(interval)) {
        const b = document.createElement('button')
        b.dataset.pitch = pitch
        b.textContent = names[pitch%12]
        b.setAttribute('aria-label', b.textContent+', string '+(i+1)+', fret '+fret)
        if (!interval) b.className = 'root'
        b.onclick = () => {
          stop()
          sound(pitch)
          timer = setTimeout(stop,450)
        }
        cell.append(b)
      }
      neck.append(cell)
    }
  })
  for (let i=0; i<=12; i++) {
    const label = document.createElement('span')
    label.textContent = i
    neck.append(label)
  }
}
key.onchange = scale.onchange = draw
draw()

const lessonSwitch = document.querySelector('.lesson-switch')
const lessons = lessonSwitch.querySelectorAll('button')
const screenshots = document.querySelectorAll('.screens a')
function showLesson(selected) {
  const id = selected.getAttribute('aria-controls')
  for (const button of lessons) {
    button.setAttribute('aria-pressed', String(button === selected))
    document.getElementById(button.getAttribute('aria-controls')).hidden = button !== selected
  }
  for (const screen of screenshots) screen.hidden = screen.dataset.lesson !== id
}
for (const button of lessons) button.onclick = () => showLesson(button)
showLesson(lessons[0])
lessonSwitch.hidden = false

const hearSample = document.querySelector('#hear-sample')
hearSample.hidden = false
hearSample.onclick = () => {
  key.value = '9'
  scale.value = 'Dorian'
  draw()
  location.hash = 'explore'
  neck.parentElement.scrollLeft = 0
  play.focus({preventScroll: true})
  play.click()
}
