<template>
    <div class="min-h-screen">
        <!-- Header -->
        <header
            class="sticky top-0 z-10 bg-gradient-to-br from-indigo-600 to-violet-600 text-white px-8 py-[18px] shadow-[0_2px_16px_rgba(79,70,229,0.35)]">
            <div class="max-w-[1400px] mx-auto">
                <div class="flex items-center gap-[14px]">
                    <span class="text-[2.2rem]">🎓</span>
                    <div>
                        <h1 class="text-[1.6rem] font-bold tracking-tight">SertifMaker</h1>
                        <p class="text-[0.825rem] opacity-80 mt-px">Buat sertifikat massal dengan mudah</p>
                    </div>
                </div>
            </div>
        </header>

        <main
            class="grid grid-cols-[380px_1fr] max-[900px]:grid-cols-1 gap-5 max-w-[1400px] mx-auto mt-6 px-5 pb-12 items-start">
            <!-- ===== Controls Panel ===== -->
            <div
                class="bg-white rounded-2xl shadow-[0_1px_3px_rgba(0,0,0,0.07),0_4px_20px_rgba(0,0,0,0.06)] p-6 flex flex-col gap-[22px] sticky top-[82px]">

                <!-- Step 1: Upload Template -->
                <div class="flex flex-col gap-3">
                    <div class="flex items-center gap-2.5">
                        <span
                            class="inline-flex items-center justify-center w-[22px] h-[22px] bg-indigo-600 text-white rounded-full text-[0.72rem] font-bold shrink-0">1</span>
                        <h2 class="text-[0.92rem] font-semibold text-slate-700">Template Sertifikat</h2>
                    </div>
                    <label class="block border-2 rounded-xl p-[18px] cursor-pointer transition-all duration-200" :class="imageElement
                        ? 'border-emerald-500 bg-emerald-50'
                        : 'border-dashed border-slate-300 bg-slate-50 hover:border-indigo-600 hover:bg-indigo-50'">
                        <input type="file" accept="image/png,image/jpeg,image/jpg,image/webp" @change="onImageUpload"
                            hidden />
                        <div class="flex items-center gap-[14px]">
                            <span class="text-[1.7rem] shrink-0">{{ imageElement ? '✅' : '📁' }}</span>
                            <div v-if="!imageElement">
                                <div class="text-sm font-medium text-slate-700">Klik untuk upload gambar</div>
                                <div class="text-xs text-slate-400 mt-0.5">PNG, JPG, atau WEBP</div>
                            </div>
                            <div v-else>
                                <div class="text-sm font-medium text-slate-700 break-all">{{ imageFileName }}</div>
                                <div class="text-xs text-slate-400 mt-0.5">
                                    {{ imageElement.naturalWidth }} × {{ imageElement.naturalHeight }}px · Klik untuk
                                    ganti
                                </div>
                            </div>
                        </div>
                    </label>
                </div>

                <!-- Step 2: Name List -->
                <div class="flex flex-col gap-3 pt-5 border-t border-slate-100">
                    <div class="flex items-center gap-2.5">
                        <span
                            class="inline-flex items-center justify-center w-[22px] h-[22px] bg-indigo-600 text-white rounded-full text-[0.72rem] font-bold shrink-0">2</span>
                        <h2 class="text-[0.92rem] font-semibold text-slate-700">Daftar Nama</h2>
                    </div>
                    <textarea v-model="namesText"
                        class="w-full border border-slate-200 rounded-lg px-3 py-2.5 text-sm font-[inherit] resize-y leading-relaxed text-slate-800 transition-colors focus:outline-none focus:border-indigo-600 focus:ring-2 focus:ring-indigo-100"
                        placeholder="Masukkan satu nama per baris:&#10;Ahmad Fauzi&#10;Budi Santoso&#10;Citra Dewi"
                        rows="6" />
                    <div class="text-[0.8rem]"
                        :class="nameList.length > 0 ? 'text-emerald-500 font-medium' : 'text-slate-400'">
                        {{ nameList.length > 0 ? `${nameList.length} nama siap dibuat` : 'Belum ada nama' }}
                    </div>
                </div>

                <!-- Step 3: Text Settings -->
                <div class="flex flex-col gap-3 pt-5 border-t border-slate-100">
                    <div class="flex items-center gap-2.5">
                        <span
                            class="inline-flex items-center justify-center w-[22px] h-[22px] bg-indigo-600 text-white rounded-full text-[0.72rem] font-bold shrink-0">3</span>
                        <h2 class="text-[0.92rem] font-semibold text-slate-700">Pengaturan Teks</h2>
                    </div>
                    <div class="flex flex-col gap-2.5">
                        <div class="flex items-center gap-2">
                            <label class="text-[0.8rem] text-slate-500 min-w-[100px] shrink-0">Font</label>
                            <select v-model="textSettings.fontFamily" @change="redrawPreview"
                                class="flex-1 px-2.5 py-1.5 border border-slate-200 rounded-md text-[0.85rem] text-slate-800 transition-colors focus:outline-none focus:border-indigo-600">
                                <option v-for="f in fontOptions" :key="f.value" :value="f.value">{{ f.label }}</option>
                            </select>
                        </div>
                        <div class="flex items-center gap-2">
                            <label class="text-[0.8rem] text-slate-500 min-w-[100px] shrink-0">Ukuran (px)</label>
                            <input type="number" v-model.number="textSettings.fontSize" min="8" max="800" step="2"
                                @input="redrawPreview"
                                class="flex-1 px-2.5 py-1.5 border border-slate-200 rounded-md text-[0.85rem] text-slate-800 transition-colors focus:outline-none focus:border-indigo-600" />
                        </div>
                        <div class="flex items-center gap-2">
                            <label class="text-[0.8rem] text-slate-500 min-w-[100px] shrink-0">Warna Teks</label>
                            <div class="flex items-center gap-1.5 flex-1">
                                <input type="color" v-model="textSettings.color" @input="redrawPreview"
                                    class="w-9 h-8 p-0.5 border border-slate-200 rounded-md cursor-pointer shrink-0" />
                                <input type="text" v-model="textSettings.color" @input="redrawPreview"
                                    class="flex-1 px-2.5 py-1.5 border border-slate-200 rounded-md text-[0.8rem] font-mono text-slate-800 focus:outline-none focus:border-indigo-600" />
                            </div>
                        </div>
                        <div class="flex items-center gap-2">
                            <label class="text-[0.8rem] text-slate-500 min-w-[100px] shrink-0">Stroke (border)</label>
                            <input type="number" v-model.number="textSettings.strokeWidth" min="0" max="30"
                                @input="redrawPreview"
                                class="flex-1 px-2.5 py-1.5 border border-slate-200 rounded-md text-[0.85rem] text-slate-800 transition-colors focus:outline-none focus:border-indigo-600" />
                        </div>
                        <div v-show="textSettings.strokeWidth > 0" class="flex items-center gap-2">
                            <label class="text-[0.8rem] text-slate-500 min-w-[100px] shrink-0">Warna Stroke</label>
                            <div class="flex items-center gap-1.5 flex-1">
                                <input type="color" v-model="textSettings.strokeColor" @input="redrawPreview"
                                    class="w-9 h-8 p-0.5 border border-slate-200 rounded-md cursor-pointer shrink-0" />
                                <input type="text" v-model="textSettings.strokeColor" @input="redrawPreview"
                                    class="flex-1 px-2.5 py-1.5 border border-slate-200 rounded-md text-[0.8rem] font-mono text-slate-800 focus:outline-none focus:border-indigo-600" />
                            </div>
                        </div>
                    </div>
                    <div class="flex items-center gap-2 mt-1">
                        <label class="text-[0.8rem] text-slate-500 min-w-[100px] shrink-0">Style</label>
                        <div class="flex gap-1">
                            <button
                                class="px-3.5 py-1.5 border rounded-md cursor-pointer text-sm font-bold transition-all"
                                :class="textSettings.bold ? 'bg-indigo-600 border-indigo-600 text-white' : 'border-slate-200 bg-white text-slate-600'"
                                @click="textSettings.bold = !textSettings.bold; redrawPreview()">B</button>
                            <button class="px-3.5 py-1.5 border rounded-md cursor-pointer text-sm italic transition-all"
                                :class="textSettings.italic ? 'bg-indigo-600 border-indigo-600 text-white' : 'border-slate-200 bg-white text-slate-600'"
                                @click="textSettings.italic = !textSettings.italic; redrawPreview()">I</button>
                        </div>
                    </div>
                    <div class="flex items-center gap-2 mt-1">
                        <label class="text-[0.8rem] text-slate-500 min-w-[100px] shrink-0">Rata</label>
                        <div class="flex gap-1">
                            <button v-for="a in alignOptions" :key="a.value"
                                class="px-3.5 py-1.5 border rounded-md cursor-pointer text-sm transition-all"
                                :class="textSettings.align === a.value ? 'bg-indigo-600 border-indigo-600 text-white' : 'border-slate-200 bg-white text-slate-600'"
                                @click="textSettings.align = a.value as CanvasTextAlign; redrawPreview()">
                                {{ a.icon }}
                            </button>
                        </div>
                    </div>
                </div>

                <!-- Generate Button -->
                <button
                    class="w-full py-3.5 mt-1 bg-gradient-to-br from-indigo-600 to-violet-600 text-white border-none rounded-xl text-[0.95rem] font-semibold cursor-pointer transition-all flex items-center justify-center gap-2 enabled:hover:-translate-y-px enabled:hover:shadow-[0_6px_20px_rgba(79,70,229,0.4)] disabled:opacity-50 disabled:cursor-not-allowed"
                    :disabled="!canGenerate || isGenerating" @click="generateAll">
                    <span v-if="isGenerating" class="inline-block animate-spin">⟳</span>
                    <span v-if="isGenerating">Generating {{ generateProgress }}/{{ nameList.length }}...</span>
                    <span v-else>⬇ Download {{ nameList.length > 0 ? nameList.length : '' }} Sertifikat (.zip)</span>
                </button>
            </div>

            <!-- ===== Preview Panel ===== -->
            <div
                class="bg-white rounded-2xl shadow-[0_1px_3px_rgba(0,0,0,0.07),0_4px_20px_rgba(0,0,0,0.06)] p-6 flex flex-col gap-3.5">
                <div class="flex flex-col gap-1">
                    <div class="flex items-center gap-2.5">
                        <span
                            class="inline-flex items-center justify-center w-[22px] h-[22px] bg-indigo-600 text-white rounded-full text-[0.72rem] font-bold shrink-0">4</span>
                        <h2 class="text-[0.92rem] font-semibold text-slate-700">Preview &amp; Posisi Teks</h2>
                    </div>
                    <p class="text-[0.825rem] text-slate-400 pl-8">
                        {{ imageElement ?
                            'Klik atau drag pada gambar untuk mengatur posisi nama'
                            :
                            'Upload template terlebih dahulu untuk melihat preview'
                        }}
                    </p>
                </div>

                <!-- Name Navigator -->
                <div class="flex items-center gap-2 bg-slate-50 px-3 py-2 rounded-lg border border-slate-200"
                    v-if="nameList.length > 0">
                    <button
                        class="bg-transparent border border-slate-200 rounded-md w-[30px] h-[30px] text-xl cursor-pointer text-indigo-600 flex items-center justify-center transition-all shrink-0 enabled:hover:bg-indigo-600 enabled:hover:text-white enabled:hover:border-indigo-600 disabled:opacity-30 disabled:cursor-default"
                        @click="prevPreview" :disabled="previewIndex === 0">‹</button>
                    <select v-model="previewIndex"
                        class="flex-1 px-2 py-1.5 border border-slate-200 rounded-md text-sm text-slate-800 focus:outline-none focus:border-indigo-600">
                        <option v-for="(name, i) in nameList" :key="i" :value="i">{{ name }}</option>
                    </select>
                    <button
                        class="bg-transparent border border-slate-200 rounded-md w-[30px] h-[30px] text-xl cursor-pointer text-indigo-600 flex items-center justify-center transition-all shrink-0 enabled:hover:bg-indigo-600 enabled:hover:text-white enabled:hover:border-indigo-600 disabled:opacity-30 disabled:cursor-default"
                        @click="nextPreview" :disabled="previewIndex === nameList.length - 1">›</button>
                    <span class="text-[0.8rem] text-slate-400 whitespace-nowrap">{{ previewIndex + 1 }} / {{
                        nameList.length }}</span>
                </div>

                <!-- Canvas Wrapper -->
                <div
                    class="rounded-xl overflow-hidden bg-slate-950 min-h-[320px] flex items-center justify-center flex-1">
                    <div v-if="!imageElement" class="text-center text-slate-600 p-10">
                        <div class="text-5xl mb-3">🖼️</div>
                        <div>Upload template sertifikat untuk melihat preview</div>
                    </div>
                    <canvas v-show="imageElement" ref="previewCanvas" class="max-w-full max-h-[62vh] h-auto block"
                        :style="{ cursor: isDragging ? 'grabbing' : 'crosshair' }" @mousedown="onCanvasMouseDown"
                        @mousemove="onCanvasMouseMove" />
                </div>

                <!-- Position Info & Manual Input -->
                <div v-if="imageElement" class="flex flex-col gap-2.5">
                    <div
                        class="flex items-center gap-2.5 flex-wrap px-3.5 py-2.5 bg-slate-50 rounded-lg border border-slate-200">
                        <div class="flex items-center gap-1.5">
                            <span class="text-xs text-slate-400 uppercase tracking-wide font-semibold">X</span>
                            <span class="text-[0.9rem] font-bold text-indigo-600">{{ Math.round(textPosition.xPercent)
                            }}%</span>
                            <span class="text-xs text-slate-400">({{ Math.round(textPosition.xPercent / 100 *
                                imageElement.naturalWidth) }}px)</span>
                        </div>
                        <div class="text-slate-200 text-lg">|</div>
                        <div class="flex items-center gap-1.5">
                            <span class="text-xs text-slate-400 uppercase tracking-wide font-semibold">Y</span>
                            <span class="text-[0.9rem] font-bold text-indigo-600">{{ Math.round(textPosition.yPercent)
                            }}%</span>
                            <span class="text-xs text-slate-400">({{ Math.round(textPosition.yPercent / 100 *
                                imageElement.naturalHeight) }}px)</span>
                        </div>
                        <div class="text-xs text-slate-400 w-full">pada gambar {{ imageElement.naturalWidth }}×{{
                            imageElement.naturalHeight }}px</div>
                    </div>
                    <div class="flex gap-3.5">
                        <label class="flex items-center gap-2 text-[0.8rem] text-slate-500 font-medium">
                            X %
                            <input type="number" v-model.number="textPosition.xPercent" min="0" max="100" step="0.5"
                                @input="redrawPreview"
                                class="w-20 px-2.5 py-1.5 border border-slate-200 rounded-md text-[0.85rem] text-center text-slate-800 focus:outline-none focus:border-indigo-600" />
                        </label>
                        <label class="flex items-center gap-2 text-[0.8rem] text-slate-500 font-medium">
                            Y %
                            <input type="number" v-model.number="textPosition.yPercent" min="0" max="100" step="0.5"
                                @input="redrawPreview"
                                class="w-20 px-2.5 py-1.5 border border-slate-200 rounded-md text-[0.85rem] text-center text-slate-800 focus:outline-none focus:border-indigo-600" />
                        </label>
                    </div>
                </div>
            </div>
        </main>
    </div>
</template>

<script setup lang="ts">
import { ref, reactive, computed, watch, nextTick, onMounted, onUnmounted } from 'vue'

useHead({
    link: [
        { rel: 'preconnect', href: 'https://fonts.googleapis.com' },
        { rel: 'preconnect', href: 'https://fonts.gstatic.com', crossorigin: 'anonymous' },
        {
            rel: 'stylesheet',
            href: 'https://fonts.googleapis.com/css2?family=Cinzel:wght@400;700&family=Playfair+Display:ital,wght@0,400;0,700;1,400&family=EB+Garamond:ital,wght@0,400;0,700;1,400&family=Dancing+Script:wght@400;700&family=Great+Vibes&family=Inter:wght@300;400;500;600;700&display=swap'
        }
    ]
})

// ========== State ==========
const imageElement = ref<HTMLImageElement | null>(null)
const imageFileName = ref('')
const namesText = ref('')
const previewCanvas = ref<HTMLCanvasElement | null>(null)
const previewIndex = ref(0)
const isGenerating = ref(false)
const generateProgress = ref(0)
const isDragging = ref(false)

const textSettings = reactive({
    fontFamily: 'Georgia',
    fontSize: 64,
    color: '#1a1a2e',
    strokeWidth: 0,
    strokeColor: '#ffffff',
    bold: false,
    italic: false,
    align: 'center' as CanvasTextAlign,
})

const textPosition = reactive({
    xPercent: 50,
    yPercent: 52,
})

const fontOptions = [
    { label: 'Arial', value: 'Arial' },
    { label: 'Georgia', value: 'Georgia' },
    { label: 'Times New Roman', value: 'Times New Roman' },
    { label: 'Verdana', value: 'Verdana' },
    { label: 'Trebuchet MS', value: 'Trebuchet MS' },
    { label: 'Courier New', value: 'Courier New' },
    { label: 'Impact', value: 'Impact' },
    { label: 'Palatino Linotype', value: 'Palatino Linotype' },
    { label: 'Cinzel (Sertifikat)', value: 'Cinzel' },
    { label: 'Playfair Display', value: 'Playfair Display' },
    { label: 'EB Garamond', value: 'EB Garamond' },
    { label: 'Dancing Script', value: 'Dancing Script' },
    { label: 'Great Vibes', value: 'Great Vibes' },
]

const alignOptions = [
    { value: 'left', icon: '⬅' },
    { value: 'center', icon: '↔' },
    { value: 'right', icon: '➡' },
]

// ========== Computed ==========
const nameList = computed(() =>
    namesText.value
        .split('\n')
        .map(n => n.trim())
        .filter(n => n.length > 0)
)

const canGenerate = computed(() => !!imageElement.value && nameList.value.length > 0)

const previewName = computed(() => nameList.value[previewIndex.value] || 'Nama Peserta')

// ========== Watchers ==========
watch(namesText, () => {
    if (previewIndex.value >= nameList.value.length) {
        previewIndex.value = Math.max(0, nameList.value.length - 1)
    }
    redrawPreview()
})

watch(previewIndex, redrawPreview)

// ========== Methods ==========
function onImageUpload(event: Event) {
    const input = event.target as HTMLInputElement
    const file = input.files?.[0]
    if (!file) return

    imageFileName.value = file.name

    const img = new Image()
    img.onload = () => {
        imageElement.value = img
        nextTick(() => redrawPreview())
    }
    img.src = URL.createObjectURL(file)
    // Reset input so same file can be re-uploaded
    input.value = ''
}

function buildFontString(size: number): string {
    const parts: string[] = []
    if (textSettings.italic) parts.push('italic')
    if (textSettings.bold) parts.push('bold')
    parts.push(`${size}px`)
    parts.push(`"${textSettings.fontFamily}", serif`)
    return parts.join(' ')
}

function drawCertificate(
    ctx: CanvasRenderingContext2D,
    img: HTMLImageElement,
    name: string,
    xPercent: number,
    yPercent: number,
    showMarker = false
) {
    const W = ctx.canvas.width
    const H = ctx.canvas.height
    ctx.clearRect(0, 0, W, H)
    ctx.drawImage(img, 0, 0, W, H)

    const x = (xPercent / 100) * W
    const y = (yPercent / 100) * H

    ctx.font = buildFontString(textSettings.fontSize)
    ctx.textAlign = textSettings.align
    ctx.textBaseline = 'middle'

    if (textSettings.strokeWidth > 0) {
        ctx.strokeStyle = textSettings.strokeColor
        ctx.lineWidth = textSettings.strokeWidth
        ctx.lineJoin = 'round'
        ctx.strokeText(name, x, y)
    }

    ctx.fillStyle = textSettings.color
    ctx.fillText(name, x, y)

    if (showMarker) {
        drawPositionMarker(ctx, x, y, W)
    }
}

function drawPositionMarker(ctx: CanvasRenderingContext2D, x: number, y: number, W: number) {
    const size = W * 0.018
    ctx.save()
    ctx.setLineDash([])
    ctx.strokeStyle = 'rgba(255, 60, 60, 0.9)'
    ctx.fillStyle = 'rgba(255, 60, 60, 0.15)'
    ctx.lineWidth = Math.max(1.5, W * 0.002)

    ctx.beginPath()
    ctx.arc(x, y, size * 0.45, 0, Math.PI * 2)
    ctx.fill()
    ctx.stroke()

    ctx.beginPath()
    ctx.moveTo(x - size * 1.3, y)
    ctx.lineTo(x + size * 1.3, y)
    ctx.moveTo(x, y - size * 1.3)
    ctx.lineTo(x, y + size * 1.3)
    ctx.stroke()
    ctx.restore()
}

function redrawPreview() {
    const canvas = previewCanvas.value
    if (!canvas || !imageElement.value) return
    const ctx = canvas.getContext('2d')
    if (!ctx) return
    const img = imageElement.value

    canvas.width = img.naturalWidth
    canvas.height = img.naturalHeight
    drawCertificate(ctx, img, previewName.value, textPosition.xPercent, textPosition.yPercent, true)
}

function getCanvasRelativePosition(event: MouseEvent): { xPercent: number; yPercent: number } {
    const canvas = previewCanvas.value!
    const rect = canvas.getBoundingClientRect()
    const xPercent = Math.max(0, Math.min(100, ((event.clientX - rect.left) / rect.width) * 100))
    const yPercent = Math.max(0, Math.min(100, ((event.clientY - rect.top) / rect.height) * 100))
    return { xPercent, yPercent }
}

function onCanvasMouseDown(event: MouseEvent) {
    if (!imageElement.value) return
    event.preventDefault()
    isDragging.value = true
    const pos = getCanvasRelativePosition(event)
    textPosition.xPercent = pos.xPercent
    textPosition.yPercent = pos.yPercent
    redrawPreview()
}

function onCanvasMouseMove(event: MouseEvent) {
    if (!imageElement.value || !isDragging.value) return
    const pos = getCanvasRelativePosition(event)
    textPosition.xPercent = pos.xPercent
    textPosition.yPercent = pos.yPercent
    redrawPreview()
}

function onGlobalMouseUp() {
    isDragging.value = false
}

function prevPreview() {
    if (previewIndex.value > 0) previewIndex.value--
}

function nextPreview() {
    if (previewIndex.value < nameList.value.length - 1) previewIndex.value++
}

async function generateAll() {
    if (!canGenerate.value) return

    isGenerating.value = true
    generateProgress.value = 0

    try {
        const { default: JSZip } = await import('jszip')
        const zip = new JSZip()
        const img = imageElement.value!

        for (const name of nameList.value) {
            const offscreen = document.createElement('canvas')
            offscreen.width = img.naturalWidth
            offscreen.height = img.naturalHeight
            const ctx = offscreen.getContext('2d')!
            drawCertificate(ctx, img, name, textPosition.xPercent, textPosition.yPercent)

            const blob = await new Promise<Blob>((resolve, reject) => {
                offscreen.toBlob(b => b ? resolve(b) : reject(new Error('toBlob failed')), 'image/png')
            })

            const safeName = name
                .normalize('NFD')
                .replace(/[\u0300-\u036f]/g, '')
                .replace(/[<>:"/\\|?*\x00-\x1f]/g, '')
                .trim()
                .replace(/\s+/g, '_') || `sertifikat_${generateProgress.value + 1}`

            zip.file(`${safeName}.png`, blob)
            generateProgress.value++

            // Yield to browser to keep UI responsive
            await new Promise(r => setTimeout(r, 0))
        }

        const content = await zip.generateAsync({ type: 'blob' })
        const url = URL.createObjectURL(content)
        const a = document.createElement('a')
        a.href = url
        a.download = 'sertifikat.zip'
        document.body.appendChild(a)
        a.click()
        document.body.removeChild(a)
        setTimeout(() => URL.revokeObjectURL(url), 2000)
    } catch (err) {
        console.error('Generate error:', err)
        alert('Gagal generate sertifikat: ' + (err as Error).message)
    } finally {
        isGenerating.value = false
        generateProgress.value = 0
    }
}

onMounted(() => window.addEventListener('mouseup', onGlobalMouseUp))
onUnmounted(() => window.removeEventListener('mouseup', onGlobalMouseUp))
</script>
