(() => {
  'use strict';
  const $ = (selector, root = document) => root.querySelector(selector);
  const $$ = (selector, root = document) => [...root.querySelectorAll(selector)];
  const state = {
    page: 'home',
    publicData: { catalog: [], materials: [], questions: [], portfolio: [] },
    adminData: null,
    csrf: '',
    username: '',
    selectedSubjectId: '',
    selectedMaterialId: '',
    selectedResourceMode: 'materi',
    selectedAdminMode: 'materi',
    publicDataReady: false,
    pendingHistoryRestore: null,
    pendingAdminSubjectId: '',
    pendingAdminProgramId: ''
  };

  function esc(value) {
    return String(value ?? '').replace(/[&<>"']/g, char => ({
      '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;'
    }[char]));
  }
  function safeUrl(value) {
    try {
      const url = new URL(String(value));
      return ['http:', 'https:'].includes(url.protocol) ? url.href : '#';
    } catch (_) { return '#'; }
  }
  let toastTimer;
  function toast(message) {
    const el = $('#toast');
    if (!el) return;
    el.textContent = message;
    el.classList.add('show');
    window.clearTimeout(toastTimer);
    toastTimer = window.setTimeout(() => el.classList.remove('show'), 3300);
  }
  async function apiGet(action) {
    const response = await fetch(`api.php?action=${encodeURIComponent(action)}`, {
      method: 'GET', credentials: 'same-origin', cache: 'no-store', headers: { 'Accept': 'application/json' }
    });
    const payload = await response.json();
    if (!response.ok || !payload.ok) throw new Error(payload.message || 'Permintaan gagal.');
    return payload;
  }
  async function apiPost(data) {
    const response = await fetch('api.php', {
      method: 'POST', credentials: 'same-origin', headers: { 'Content-Type': 'application/json', 'Accept': 'application/json' },
      body: JSON.stringify(data)
    });
    const payload = await response.json();
    if (!response.ok || !payload.ok) throw new Error(payload.message || 'Permintaan gagal.');
    return payload;
  }
  function showApiUnavailable(message) {
    const safeMessage = esc(message || 'Data belum tersedia. Pastikan website dipasang di hosting PHP dan database telah diinstal.');
    $('#refSubject').innerHTML = '<option value="">Katalog belum tersedia</option>';
    $('#subjectResourceContent').innerHTML = '<div class="material-empty"><strong>Bahan belum tersedia</strong><p>Silakan muat ulang halaman setelah pengelola menyelesaikan konfigurasi server.</p></div>';
    $('#portfolioList').innerHTML = `<div class="portfolio-empty"><strong>Daftar hasil karya belum dapat dimuat</strong><p>${safeMessage}</p></div>`;
  }

  const pages = {
    home: 'Beranda', guide: 'Petunjuk', competency: 'Kompetensi', canvaBasics: 'Proyek 1',
    lk: 'Proyek 2', presentation: 'Proyek 3', video: 'Proyek 4', glossary: 'Glosarium',
    workflow: 'Alur Belajar', portfolio: 'Hasil Karya', references: 'Referensi', admin: 'Panel Pengelola'
  };
  const isMobile = () => window.matchMedia('(max-width: 880px)').matches;
  const HISTORY_KEY = '__ruangAjarView';
  const validResourceModes = ['materi', 'bankSoal'];
  if ('scrollRestoration' in window.history) window.history.scrollRestoration = 'manual';

  function captureViewState() {
    return {
      version: 1,
      page: state.page,
      reference: {
        grade: $('#refGrade')?.value || 'X',
        programId: $('#refProgram')?.value || '',
        subjectId: state.selectedSubjectId || $('#refSubject')?.value || '',
        resourceMode: state.selectedResourceMode,
        materialId: state.selectedMaterialId || $('#refBankMaterial')?.value || ''
      },
      portfolioProject: $('#portfolioProjectFilter')?.value || '',
      glossaryQuery: $('#glossarySearch')?.value || '',
      adminMode: state.selectedAdminMode,
      adminProgramId: $('#adminSubjectProgram')?.value || state.pendingAdminProgramId || '',
      adminSubjectId: $('#adminResourceSubject')?.value || state.pendingAdminSubjectId || '',
      sidebarCollapsed: document.body.classList.contains('sidebar-collapsed'),
      scrollY: window.scrollY || 0
    };
  }
  function readViewState(entry) {
    const saved = entry && typeof entry === 'object' ? entry[HISTORY_KEY] : null;
    if (!saved || saved.version !== 1) return null;
    // Terima riwayat browser yang dibuat sebelum nama halaman disederhanakan menjadi LK.
    const normalized = saved.page === 'lkpd' ? { ...saved, page: 'lk' } : saved;
    return pages[normalized.page] ? normalized : null;
  }
  function persistViewState() {
    try {
      const entry = history.state && typeof history.state === 'object' ? { ...history.state } : {};
      entry[HISTORY_KEY] = captureViewState();
      history.replaceState(entry, '', window.location.href);
    } catch (_) { /* History API mungkin dibatasi pada konteks file lokal. */ }
  }
  function closeSidebar() {
    document.body.classList.remove('sidebar-mobile-open');
    $('#menuToggle')?.setAttribute('aria-expanded', 'false');
  }
  function toggleSidebar() {
    if (isMobile()) {
      const opened = document.body.classList.toggle('sidebar-mobile-open');
      $('#menuToggle')?.setAttribute('aria-expanded', String(opened));
    } else {
      const hidden = document.body.classList.toggle('sidebar-collapsed');
      $('#menuToggle')?.setAttribute('aria-expanded', String(!hidden));
      persistViewState();
    }
  }
  function applyAdminMode() {
    $$('[data-admin-mode]').forEach(tab => {
      const active = tab.dataset.adminMode === state.selectedAdminMode;
      tab.classList.toggle('active', active);
      tab.setAttribute('aria-selected', String(active));
    });
    if ($('#adminMaterialEditor')) $('#adminMaterialEditor').hidden = state.selectedAdminMode !== 'materi';
    if ($('#adminQuestionEditor')) $('#adminQuestionEditor').hidden = state.selectedAdminMode !== 'bankSoal';
  }
  function navigate(page, options = {}) {
    if (!pages[page]) return;
    const fromHistory = options.fromHistory === true;
    const shouldScroll = options.scroll !== false;
    if (!fromHistory && page === state.page) return;

    if (!fromHistory) {
      // Simpan keadaan halaman yang ditinggalkan sebelum menambah entri navigasi baru.
      persistViewState();
      try {
        const next = captureViewState();
        next.page = page;
        next.scrollY = 0;
        history.pushState({ [HISTORY_KEY]: next }, '', window.location.href);
      } catch (_) { /* Navigasi halaman tetap berfungsi bila History API tidak tersedia. */ }
    }

    state.page = page;
    $$('.page').forEach(section => section.classList.toggle('active', section.id === `page-${page}`));
    $$('.nav-link').forEach(link => {
      const active = link.dataset.page === page;
      link.classList.toggle('active', active);
      if (active) link.setAttribute('aria-current', 'page');
      else link.removeAttribute('aria-current');
    });
    $('#breadcrumbLabel').textContent = pages[page];
    if (isMobile()) closeSidebar();
    if (shouldScroll) window.scrollTo({ top: 0, behavior: 'smooth' });
    if (page === 'portfolio') renderPortfolio();
    if (page === 'references') renderSubjects();
    if (page === 'admin') checkAdminSession();
    if (!fromHistory) persistViewState();
  }
  function restorePublicViewState(saved) {
    if (!saved) return;
    const reference = saved.reference || {};
    const gradeSelect = $('#refGrade');
    const programSelect = $('#refProgram');
    if (gradeSelect && [...gradeSelect.options].some(option => option.value === String(reference.grade || 'X'))) {
      gradeSelect.value = String(reference.grade || 'X');
    }
    state.selectedResourceMode = validResourceModes.includes(reference.resourceMode) ? reference.resourceMode : 'materi';
    populateReferenceFilters();
    if (programSelect && [...programSelect.options].some(option => option.value === String(reference.programId || ''))) {
      programSelect.value = String(reference.programId);
    }
    state.selectedSubjectId = String(reference.subjectId || '');
    state.selectedMaterialId = '';
    renderSubjects();
    state.selectedMaterialId = String(reference.materialId || '');
    renderSubjectResources();

    const portfolioFilter = $('#portfolioProjectFilter');
    if (portfolioFilter) {
      const desired = String(saved.portfolioProject || '');
      portfolioFilter.value = [...portfolioFilter.options].some(option => option.value === desired) ? desired : '';
      renderPortfolio();
    }
    const glossarySearch = $('#glossarySearch');
    if (glossarySearch) {
      glossarySearch.value = String(saved.glossaryQuery || '');
      renderGlossary(glossarySearch.value);
    }
  }
  function restoreViewState(saved, options = {}) {
    if (!saved || !pages[saved.page]) return;
    state.selectedResourceMode = validResourceModes.includes(saved.reference?.resourceMode) ? saved.reference.resourceMode : 'materi';
    state.selectedAdminMode = saved.adminMode === 'bankSoal' ? 'bankSoal' : 'materi';
    state.pendingAdminSubjectId = String(saved.adminSubjectId || '');
    state.pendingAdminProgramId = String(saved.adminProgramId || '');
    if (typeof saved.sidebarCollapsed === 'boolean') {
      document.body.classList.toggle('sidebar-collapsed', saved.sidebarCollapsed && !isMobile());
      $('#menuToggle')?.setAttribute('aria-expanded', String(!saved.sidebarCollapsed && !isMobile()));
    }
    navigate(saved.page, { fromHistory: true, scroll: false });
    if (state.publicDataReady) restorePublicViewState(saved);
    else state.pendingHistoryRestore = saved;
    applyAdminMode();
    if (options.restoreScroll !== false) {
      window.requestAnimationFrame(() => window.scrollTo({ top: Math.max(0, Number(saved.scrollY) || 0), behavior: 'auto' }));
    }
  }
  document.addEventListener('click', event => {
    const go = event.target.closest('[data-go]');
    if (go) { navigate(go.dataset.go); return; }
    const nav = event.target.closest('[data-page]');
    if (nav) { navigate(nav.dataset.page); return; }
    const canva = event.target.closest('[data-open-canva]');
    if (canva) window.open('https://www.canva.com/', '_blank', 'noopener,noreferrer');
  });
  window.addEventListener('popstate', event => {
    const saved = readViewState(event.state);
    if (saved) restoreViewState(saved);
  });
  let scrollSaveTimer = 0;
  window.addEventListener('scroll', () => {
    window.clearTimeout(scrollSaveTimer);
    scrollSaveTimer = window.setTimeout(persistViewState, 160);
  }, { passive: true });
  $('#menuToggle')?.addEventListener('click', toggleSidebar);
  $('#closeSidebar')?.addEventListener('click', closeSidebar);
  $('#sidebarScrim')?.addEventListener('click', closeSidebar);
  window.addEventListener('resize', () => {
    if (!isMobile()) closeSidebar();
    else {
      document.body.classList.remove('sidebar-collapsed');
      $('#menuToggle')?.setAttribute('aria-expanded', 'false');
    }
  });
  document.addEventListener('keydown', event => { if (event.key === 'Escape') closeSidebar(); });

  // Public data: katalog, Materi, contoh Bank Soal dan karya yang disetujui.
  async function loadPublicData() {
    try {
      const response = await apiGet('publicData');
      state.publicData = response.data || state.publicData;
      state.publicDataReady = true;
      if (state.pendingHistoryRestore) {
        const pending = state.pendingHistoryRestore;
        state.pendingHistoryRestore = null;
        restorePublicViewState(pending);
        if (pending.scrollY) window.requestAnimationFrame(() => window.scrollTo({ top: Math.max(0, Number(pending.scrollY) || 0), behavior: 'auto' }));
      } else {
        populateReferenceFilters();
        renderSubjects();
        renderPortfolio();
      }
    } catch (error) {
      showApiUnavailable(error.message);
    }
  }

  function getProgramsForGrade(grade) {
    const seen = new Map();
    (state.publicData.catalog || []).filter(item => item.grade === grade).forEach(item => {
      seen.set(String(item.program_id), { id: String(item.program_id), name: item.program });
    });
    return [...seen.values()].sort((a, b) => a.name.localeCompare(b.name, 'id'));
  }
  function populateReferenceFilters() {
    const grade = $('#refGrade')?.value || 'X';
    const programs = getProgramsForGrade(grade);
    const programSelect = $('#refProgram');
    const previous = programSelect.value;
    programSelect.innerHTML = programs.length
      ? programs.map(item => `<option value="${esc(item.id)}">${esc(item.name)}</option>`).join('')
      : '<option value="">Belum ada program</option>';
    if (programs.some(item => item.id === previous)) programSelect.value = previous;
    renderSubjects();
  }
  function renderSubjects() {
    const subjectSelect = $('#refSubject');
    if (!subjectSelect) return;
    const grade = $('#refGrade').value || 'X';
    const programId = $('#refProgram').value;
    const rows = (state.publicData.catalog || []).filter(item => item.grade === grade && String(item.program_id) === String(programId) && item.subject_id);
    const previous = state.selectedSubjectId;
    subjectSelect.innerHTML = rows.length
      ? rows.map(item => `<option value="${esc(item.subject_id)}">${esc(item.subject)}</option>`).join('')
      : '<option value="">Belum ada mata pelajaran</option>';
    if (rows.some(row => String(row.subject_id) === String(previous))) {
      subjectSelect.value = previous;
    } else {
      state.selectedSubjectId = rows[0] ? String(rows[0].subject_id) : '';
      subjectSelect.value = state.selectedSubjectId;
    }
    state.selectedMaterialId = '';
    renderSubjectResources();
  }
  function renderSubjectResources() {
    const selected = (state.publicData.catalog || []).find(item => String(item.subject_id) === String(state.selectedSubjectId));
    const title = $('#selectedSubjectTitle');
    const content = $('#subjectResourceContent');
    if (!selected || !selected.subject_id) {
      title.textContent = 'Materi dan Bank Soal';
      $('#bankQuestionFilter').hidden = true;
      content.innerHTML = '<div class="material-empty"><strong>Pilih kelas, program, dan mata pelajaran terlebih dahulu</strong><p>Bahan pembelajaran akan tampil setelah pilihan mata pelajaran tersedia.</p></div>';
      return;
    }
    title.textContent = selected.subject;
    const subjectId = String(selected.subject_id);
    const materials = (state.publicData.materials || []).filter(item => String(item.subject_id) === subjectId);
    $$('[data-resource-mode]').forEach(tab => {
      const active = tab.dataset.resourceMode === state.selectedResourceMode;
      tab.classList.toggle('active', active);
      tab.setAttribute('aria-selected', String(active));
    });
    if (state.selectedResourceMode === 'materi') {
      $('#bankQuestionFilter').hidden = true;
      content.innerHTML = materials.length ? materials.map((item, index) => `<article class="material-card"><span class="material-index">${String(index + 1).padStart(2, '0')}</span><div><strong>${esc(item.title)}</strong><p>${esc(item.description || '')}</p>${item.url ? `<a href="${esc(safeUrl(item.url))}" target="_blank" rel="noopener noreferrer">Buka bahan ↗</a>` : ''}</div></article>`).join('') : '<div class="material-empty"><strong>Belum ada materi untuk mata pelajaran ini</strong><p>Materi akan ditampilkan setelah pengelola menambahkan dan memublikasikannya.</p></div>';
      return;
    }

    $('#bankQuestionFilter').hidden = false;
    const materialSelect = $('#refBankMaterial');
    const previousMaterial = state.selectedMaterialId || materialSelect.value;
    materialSelect.innerHTML = materials.length
      ? '<option value="">Pilih materi</option>' + materials.map(item => `<option value="${esc(item.id)}">${esc(item.title)}</option>`).join('')
      : '<option value="">Belum ada materi</option>';
    if (materials.some(item => String(item.id) === String(previousMaterial))) {
      materialSelect.value = previousMaterial;
      state.selectedMaterialId = String(previousMaterial);
    } else {
      materialSelect.value = '';
      state.selectedMaterialId = '';
    }
    if (!materials.length) {
      content.innerHTML = '<div class="material-empty"><strong>Belum ada materi untuk mata pelajaran ini</strong><p>Pengelola perlu menambahkan materi terlebih dahulu sebelum mengaitkan contoh Bank Soal.</p></div>';
      return;
    }
    if (!state.selectedMaterialId) {
      content.innerHTML = '<div class="material-empty"><strong>Pilih materi terlebih dahulu</strong><p>Contoh Bank Soal akan ditampilkan khusus untuk materi yang dipilih, sehingga soal dari materi lain tidak tercampur.</p></div>';
      return;
    }
    const items = (state.publicData.questions || []).filter(item => String(item.subject_id) === subjectId && String(item.material_id) === String(state.selectedMaterialId));
    content.innerHTML = items.length ? items.map((item, index) => {
      const options = Array.isArray(item.options) ? item.options : [];
      const answer = options[Number(item.answer_index)] || '';
      return `<article class="question-bank-card"><span class="material-index">CONTOH ${String(index + 1).padStart(2, '0')}</span><strong>${esc(item.question)}</strong>${options.length ? `<ol type="A">${options.map(option => `<li>${esc(option)}</li>`).join('')}</ol>` : ''}<p class="question-answer"><b>Kunci contoh:</b> ${esc(answer || 'Belum ditentukan')}</p>${item.explanation ? `<p class="question-explanation"><b>Pembahasan:</b> ${esc(item.explanation)}</p>` : ''}</article>`;
    }).join('') : '<div class="material-empty"><strong>Belum ada contoh Bank Soal untuk materi ini</strong><p>Contoh soal akan tampil setelah pengelola menambahkan dan memublikasikan soal yang dikaitkan dengan materi ini.</p></div>';
  }
  document.addEventListener('click', event => {
    const modeButton = event.target.closest('[data-resource-mode]');
    if (modeButton) {
      state.selectedResourceMode = modeButton.dataset.resourceMode;
      state.selectedMaterialId = '';
      renderSubjectResources();
      persistViewState();
    }
  });
  $('#refGrade')?.addEventListener('change', () => { populateReferenceFilters(); persistViewState(); });
  $('#refProgram')?.addEventListener('change', () => { renderSubjects(); persistViewState(); });
  $('#refSubject')?.addEventListener('change', event => {
    state.selectedSubjectId = event.currentTarget.value;
    state.selectedMaterialId = '';
    renderSubjectResources();
    persistViewState();
  });
  $('#refBankMaterial')?.addEventListener('change', event => {
    state.selectedMaterialId = event.currentTarget.value;
    renderSubjectResources();
    persistViewState();
  });

  // Kiriman pengunjung disimpan di database pusat dengan status menunggu verifikasi.
  const projectTypeMap = {
    'LK Digital': 'Proyek 2 - LK Digital',
    'Presentasi': 'Proyek 3 - Presentasi',
    'Video Pembelajaran': 'Proyek 4 - Video Pembelajaran'
  };
  $$('[data-project-form]').forEach(form => form.addEventListener('submit', async event => {
    event.preventDefault();
    const formData = new FormData(form);
    const submit = $('button[type="submit"]', form);
    submit.disabled = true;
    try {
      const response = await apiPost({
        action: 'submitPortfolio',
        project_type: projectTypeMap[form.dataset.projectForm] || form.dataset.projectForm,
        title: formData.get('title'), grade: formData.get('grade'),
        subject_name: formData.get('subject'), url: formData.get('url')
      });
      form.reset();
      toast(response.message || 'Karya berhasil dikirim.');
      await loadPublicData();
      $('#portfolioProjectFilter').value = projectTypeMap[form.dataset.projectForm] || form.dataset.projectForm;
      navigate('portfolio');
    } catch (error) {
      toast(error.message || 'Karya belum dapat dikirim. Pastikan website sudah terhubung dengan database.');
    } finally { submit.disabled = false; }
  }));

  function renderPortfolio() {
    const items = state.publicData.portfolio || [];
    const filter = $('#portfolioProjectFilter')?.value || '';
    const list = $('#portfolioList');
    const count = $('#portfolioProjectCount');
    if (!filter) {
      count.textContent = 'Pilih salah satu proyek untuk menampilkan karya yang telah disetujui.';
      list.innerHTML = '<div class="portfolio-empty"><strong>Pilih proyek terlebih dahulu</strong><p>Daftar karya akan ditampilkan secara terpisah sesuai proyek yang dipilih.</p></div>';
      return;
    }
    const selectedItems = items.filter(item => String(item.project_type) === filter);
    count.textContent = `${selectedItems.length} karya disetujui pada ${filter}.`;
    if (!selectedItems.length) {
      list.innerHTML = '<div class="portfolio-empty"><strong>Belum ada karya yang disetujui untuk proyek ini</strong><p>Karya akan muncul di sini setelah pengelola menyetujui kiriman yang sesuai dengan proyek pilihan.</p></div>';
      return;
    }
    const icon = filter.includes('LK Digital') ? '▤' : filter.includes('Presentasi') ? '▧' : '▷';
    list.innerHTML = selectedItems.map(item => {
      const date = item.created_at ? new Date(String(item.created_at).replace(' ', 'T')).toLocaleDateString('id-ID') : '';
      return `<article class="portfolio-item"><span class="portfolio-item-icon">${icon}</span><div class="portfolio-item-main"><strong>${esc(item.title)}</strong><p>${esc(filter)} · Kelas ${esc(item.grade)} · ${esc(item.subject_name)}${date ? ` · ${esc(date)}` : ''}</p><a href="${esc(safeUrl(item.url))}" target="_blank" rel="noopener noreferrer">Buka karya ↗</a></div></article>`;
    }).join('');
  }
  $('#portfolioProjectFilter')?.addEventListener('change', () => { renderPortfolio(); persistViewState(); });

  // Glossary search.
  const glossary = [
    ['Aksesibilitas', 'Kemudahan suatu media untuk digunakan dan dipahami oleh pengguna dengan kebutuhan yang beragam.'],
    ['Animasi', 'Efek gerak pada teks, gambar, atau elemen desain untuk membantu penyajian informasi.'],
    ['Audio', 'Suara seperti narasi, musik, atau efek suara yang menjadi bagian dari media.'],
    ['Elemen', 'Objek desain di Canva, misalnya garis, bentuk, ikon, ilustrasi, dan grafik.'],
    ['Ekspor', 'Proses mengunduh atau menghasilkan file akhir dari desain, misalnya PDF, PNG, atau MP4.'],
    ['Font / Tipografi', 'Bentuk dan pengaturan huruf yang digunakan untuk menyampaikan informasi.'],
    ['Hyperlink', 'Tautan yang mengarahkan pengguna ke halaman, dokumen, situs, atau slide lain.'],
    ['Kanvas', 'Area kerja tempat pengguna menyusun dan mengatur elemen desain.'],
    ['Layout', 'Tata letak atau susunan elemen di dalam halaman atau slide.'],
    ['LK Digital', 'Lembar kerja dalam format digital yang memuat petunjuk, materi, aktivitas, dan ruang respons.'],
    ['MP4', 'Format file video yang umum digunakan untuk menyimpan dan membagikan video.'],
    ['Presentasi 16:9', 'Format presentasi layar lebar yang umum digunakan pada layar komputer dan proyektor.'],
    ['Template', 'Desain siap pakai yang dapat disesuaikan dengan kebutuhan pengguna.'],
    ['Timeline', 'Garis waktu pada editor video untuk mengatur urutan dan durasi klip, teks, serta audio.'],
    ['Unggahan / Uploads', 'Area Canva untuk memasukkan file milik pengguna, seperti foto, video, dan audio.'],
    ['White space', 'Ruang kosong dalam desain yang membantu konten lebih teratur dan mudah dibaca.']
  ];
  function renderGlossary(query = '') {
    const normalized = query.trim().toLocaleLowerCase('id');
    const filtered = glossary.filter(([term, definition]) => `${term} ${definition}`.toLocaleLowerCase('id').includes(normalized));
    $('#glossaryList').innerHTML = filtered.length ? filtered.map(([term, definition]) => `<dl class="glossary-item"><dt>${esc(term)}</dt><dd>${esc(definition)}</dd></dl>`).join('') : '<div class="glossary-empty">Tidak ada istilah yang cocok dengan pencarian.</div>';
  }
  $('#glossarySearch')?.addEventListener('input', event => { renderGlossary(event.target.value); persistViewState(); });

  // Admin login and content management.
  async function checkAdminSession() {
    try {
      const response = await apiGet('adminData');
      state.csrf = response.csrf || '';
      state.adminData = response.data;
      state.username = response.data?.account?.username || state.username;
      $('#adminLoginPanel').hidden = true;
      $('#adminDashboard').hidden = false;
      $('#adminWelcome').textContent = state.username ? `Selamat datang, ${state.username}` : 'Dashboard pengelola';
      renderAdmin();
    } catch (_) {
      $('#adminLoginPanel').hidden = false;
      $('#adminDashboard').hidden = true;
    }
  }
  $('#adminLoginForm')?.addEventListener('submit', async event => {
    event.preventDefault();
    const form = event.currentTarget;
    const data = new FormData(form);
    const button = $('button[type="submit"]', form);
    button.disabled = true;
    try {
      const response = await apiPost({ action: 'login', username: data.get('username'), password: data.get('password') });
      state.csrf = response.csrf || '';
      state.username = response.username || String(data.get('username'));
      form.reset();
      await checkAdminSession();
      toast(response.message || 'Berhasil masuk.');
    } catch (error) { toast(error.message); }
    finally { button.disabled = false; }
  });
  async function adminAction(action, fields = {}) {
    const response = await apiPost({ action, csrf: state.csrf, ...fields });
    toast(response.message || 'Perubahan disimpan.');
    await refreshAdmin();
    await loadPublicData();
    return response;
  }
  async function refreshAdmin() {
    const response = await apiGet('adminData');
    state.csrf = response.csrf || state.csrf;
    state.adminData = response.data;
    renderAdmin();
  }
  $('#adminLogout')?.addEventListener('click', async () => {
    try {
      await apiPost({ action: 'logout', csrf: state.csrf });
      state.csrf = ''; state.adminData = null; state.username = '';
      $('#adminLoginPanel').hidden = false; $('#adminDashboard').hidden = true;
      toast('Anda telah keluar.');
    } catch (error) { toast(error.message); }
  });

  $('#adminForgotForm')?.addEventListener('submit', async event => {
    event.preventDefault();
    const form = event.currentTarget;
    const button = $('button[type="submit"]', form);
    button.disabled = true;
    try {
      const response = await apiPost({ action: 'requestPasswordReset', email: form.elements.email.value });
      toast(response.message || 'Periksa email pemulihan Anda.');
      form.reset();
    } catch (error) { toast(error.message); }
    finally { button.disabled = false; }
  });

  $('#adminIdentityForm')?.addEventListener('submit', async event => {
    event.preventDefault();
    const form = event.currentTarget;
    const button = $('button[type="submit"]', form);
    button.disabled = true;
    try {
      await adminAction('changeAdminIdentity', {
        username: form.elements.username.value,
        email: form.elements.email.value,
        current_password: form.elements.current_password.value
      });
      form.elements.current_password.value = '';
    } catch (error) { toast(error.message); }
    finally { button.disabled = false; }
  });

  $('#adminPasswordForm')?.addEventListener('submit', async event => {
    event.preventDefault();
    const form = event.currentTarget;
    if (form.elements.new_password.value !== form.elements.confirm_password.value) {
      toast('Konfirmasi password baru tidak sama.'); return;
    }
    const button = $('button[type="submit"]', form);
    button.disabled = true;
    try {
      const response = await apiPost({
        action: 'changeAdminPassword', csrf: state.csrf,
        current_password: form.elements.current_password.value,
        new_password: form.elements.new_password.value,
        confirm_password: form.elements.confirm_password.value
      });
      state.csrf = response.csrf || state.csrf;
      toast(response.message || 'Password berhasil diperbarui.');
      form.reset();
      await refreshAdmin();
    } catch (error) { toast(error.message); }
    finally { button.disabled = false; }
  });

  function selectedAdminSubjectId() { return $('#adminResourceSubject')?.value || ''; }
  function renderAdmin() {
    if (!state.adminData) return;
    const d = state.adminData;
    if (d.account) {
      state.username = d.account.username || state.username;
      $('#adminWelcome').textContent = state.username ? `Selamat datang, ${state.username}` : 'Dashboard pengelola';
      const identityForm = $('#adminIdentityForm');
      if (identityForm) {
        identityForm.elements.username.value = d.account.username || '';
        identityForm.elements.email.value = d.account.pending_email || d.account.email || '';
        identityForm.elements.current_password.value = '';
      }
      const status = $('#adminAccountEmailStatus');
      if (status) {
        if (d.account.pending_email) status.textContent = `Menunggu verifikasi untuk ${d.account.pending_email}. Email lama tetap aktif sampai tautan konfirmasi dibuka.`;
        else if (d.account.email_verified_at) status.textContent = `Email pemulihan terverifikasi: ${d.account.email}`;
        else status.textContent = `Email ${d.account.email || '(belum diatur)'} belum diverifikasi. Simpan email tersebut untuk mengirim tautan verifikasi.`;
      }
    }
    const pending = d.portfolio.filter(item => item.status === 'pending').length;
    $('#adminStats').innerHTML = [
      [d.programs.length, 'Program / konsentrasi'],
      [d.subjects.length, 'Mata pelajaran'],
      [d.materials.length, 'Materi'],
      [d.questions.length, 'Contoh Bank Soal'],
      [pending, 'Menunggu verifikasi']
    ].map(([value, label]) => `<div class="admin-stat"><b>${esc(value)}</b><span>${esc(label)}</span></div>`).join('');

    const programOptions = d.programs.map(item => `<option value="${esc(item.id)}">Kelas ${esc(item.grade)} · ${esc(item.name)}</option>`).join('');
    const subjectProgram = $('#adminSubjectProgram');
    const oldProgram = state.pendingAdminProgramId || subjectProgram.value;
    subjectProgram.innerHTML = programOptions;
    if (d.programs.some(item => String(item.id) === String(oldProgram))) subjectProgram.value = oldProgram;
    state.pendingAdminProgramId = '';

    const adminSubjectSelect = $('#adminResourceSubject');
    const oldSubject = state.pendingAdminSubjectId || adminSubjectSelect.value;
    adminSubjectSelect.innerHTML = d.subjects.map(item => `<option value="${esc(item.id)}">Kelas ${esc(item.grade)} · ${esc(item.program)} — ${esc(item.name)}</option>`).join('');
    if (d.subjects.some(item => String(item.id) === String(oldSubject))) adminSubjectSelect.value = oldSubject;
    state.pendingAdminSubjectId = '';

    $('#adminProgramList').innerHTML = d.programs.map(item => `<div class="admin-list-row"><div><b>Kelas ${esc(item.grade)}</b><span>${esc(item.name)}</span></div><button type="button" class="text-link" data-edit-program="${esc(item.id)}">Ubah</button></div>`).join('') || '<p class="admin-empty">Belum ada program.</p>';
    renderAdminSubjects();
    renderAdminResources();
    renderAdminPortfolio();
    applyAdminMode();
  }
  function renderAdminSubjects() {
    const programId = $('#adminSubjectProgram').value;
    const rows = (state.adminData?.subjects || []).filter(item => String(item.program_id) === String(programId));
    $('#adminSubjectList').innerHTML = rows.map(item => `<div class="admin-list-row"><div><b>${esc(item.name)}</b><span>Kelas ${esc(item.grade)} · ${esc(item.program)}</span></div><div class="admin-row-actions"><button type="button" class="text-link" data-edit-subject="${esc(item.id)}">Ubah</button><button type="button" class="text-link danger-link" data-delete-subject="${esc(item.id)}">Hapus</button></div></div>`).join('') || '<p class="admin-empty">Belum ada mata pelajaran pada program ini.</p>';
  }
  function renderAdminResources() {
    const subjectId = selectedAdminSubjectId();
    const materials = (state.adminData?.materials || []).filter(item => String(item.subject_id) === String(subjectId));
    const questions = (state.adminData?.questions || []).filter(item => String(item.subject_id) === String(subjectId));
    const questionMaterialSelect = $('#adminQuestionMaterial');
    const previousMaterialId = questionMaterialSelect.value;
    questionMaterialSelect.innerHTML = materials.length
      ? '<option value="">Pilih materi terkait</option>' + materials.map(item => `<option value="${esc(item.id)}">${esc(item.title)}</option>`).join('')
      : '<option value="">Tambahkan materi terlebih dahulu</option>';
    if (materials.some(item => String(item.id) === String(previousMaterialId))) questionMaterialSelect.value = previousMaterialId;
    $('#adminMaterialList').innerHTML = materials.map(item => `<div class="admin-list-row"><div><b>${esc(item.title)}</b><span>${item.is_published == 1 ? 'Dipublikasikan' : 'Draf'} · ${esc(item.description || '').slice(0, 110)}</span></div><div class="admin-row-actions"><button type="button" class="text-link" data-edit-material="${esc(item.id)}">Ubah</button><button type="button" class="text-link danger-link" data-delete-material="${esc(item.id)}">Hapus</button></div></div>`).join('') || '<p class="admin-empty">Belum ada materi untuk mata pelajaran ini.</p>';
    $('#adminQuestionList').innerHTML = questions.map(item => `<div class="admin-list-row"><div><b>${esc(item.question)}</b><span>${esc(item.material_title || 'Belum dikaitkan dengan materi')} · ${item.is_published == 1 ? 'Dipublikasikan' : 'Draf'} · ${esc((item.options || []).length)} pilihan jawaban</span></div><div class="admin-row-actions"><button type="button" class="text-link" data-edit-question="${esc(item.id)}">Ubah</button><button type="button" class="text-link danger-link" data-delete-question="${esc(item.id)}">Hapus</button></div></div>`).join('') || '<p class="admin-empty">Belum ada contoh soal untuk mata pelajaran ini.</p>';
  }
  function renderAdminPortfolio() {
    const items = state.adminData?.portfolio || [];
    $('#adminPortfolioList').innerHTML = items.length ? items.map(item => {
      const statusLabel = { pending: 'Menunggu', approved: 'Disetujui', rejected: 'Ditolak' }[item.status] || item.status;
      return `<div class="admin-list-row portfolio-admin-row"><div><b>${esc(item.title)}</b><span>${esc(item.project_type)} · Kelas ${esc(item.grade)} · ${esc(item.subject_name)} · <em class="status-${esc(item.status)}">${esc(statusLabel)}</em></span><a href="${esc(safeUrl(item.url))}" target="_blank" rel="noopener noreferrer">Lihat tautan ↗</a></div><div class="admin-row-actions">${item.status !== 'approved' ? `<button type="button" class="text-link" data-portfolio-status="approved" data-id="${esc(item.id)}">Setujui</button>` : ''}${item.status !== 'rejected' ? `<button type="button" class="text-link" data-portfolio-status="rejected" data-id="${esc(item.id)}">Tolak</button>` : ''}<button type="button" class="text-link danger-link" data-delete-portfolio="${esc(item.id)}">Hapus</button></div></div>`;
    }).join('') : '<p class="admin-empty">Belum ada kiriman hasil karya.</p>';
  }

  $('#adminSubjectProgram')?.addEventListener('change', () => { renderAdminSubjects(); persistViewState(); });
  $('#adminResourceSubject')?.addEventListener('change', () => { renderAdminResources(); persistViewState(); });
  document.addEventListener('click', async event => {
    const adminMode = event.target.closest('[data-admin-mode]');
    if (adminMode) {
      state.selectedAdminMode = adminMode.dataset.adminMode;
      $$('[data-admin-mode]').forEach(tab => tab.classList.toggle('active', tab === adminMode));
      applyAdminMode();
      persistViewState();
      return;
    }
    const editProgram = event.target.closest('[data-edit-program]');
    if (editProgram) {
      const item = state.adminData.programs.find(row => String(row.id) === String(editProgram.dataset.editProgram));
      const form = $('#adminProgramForm'); form.elements.id.value = item.id; form.elements.grade.value = item.grade; form.elements.name.value = item.name;
      form.scrollIntoView({ behavior: 'smooth', block: 'center' }); return;
    }
    const editSubject = event.target.closest('[data-edit-subject]');
    if (editSubject) {
      const item = state.adminData.subjects.find(row => String(row.id) === String(editSubject.dataset.editSubject));
      const form = $('#adminSubjectForm'); form.elements.id.value = item.id; form.elements.program_id.value = item.program_id; form.elements.name.value = item.name;
      form.scrollIntoView({ behavior: 'smooth', block: 'center' }); return;
    }
    const deleteSubject = event.target.closest('[data-delete-subject]');
    if (deleteSubject) {
      if (confirm('Hapus mata pelajaran ini beserta materi dan contoh Bank Soal yang terkait?')) {
        try { await adminAction('deleteSubject', { id: Number(deleteSubject.dataset.deleteSubject) }); }
        catch (error) { toast(error.message); }
      } return;
    }
    const editMaterial = event.target.closest('[data-edit-material]');
    if (editMaterial) {
      const item = state.adminData.materials.find(row => String(row.id) === String(editMaterial.dataset.editMaterial));
      const form = $('#adminMaterialForm'); form.elements.id.value = item.id; form.elements.title.value = item.title; form.elements.description.value = item.description || ''; form.elements.url.value = item.url || ''; form.elements.is_published.checked = String(item.is_published) === '1';
      form.scrollIntoView({ behavior: 'smooth', block: 'center' }); return;
    }
    const deleteMaterial = event.target.closest('[data-delete-material]');
    if (deleteMaterial) {
      if (confirm('Hapus materi ini?')) { try { await adminAction('deleteMaterial', { id: Number(deleteMaterial.dataset.deleteMaterial) }); } catch (error) { toast(error.message); } }
      return;
    }
    const editQuestion = event.target.closest('[data-edit-question]');
    if (editQuestion) {
      const item = state.adminData.questions.find(row => String(row.id) === String(editQuestion.dataset.editQuestion));
      const form = $('#adminQuestionForm'); form.elements.id.value = item.id; form.elements.question.value = item.question; form.elements.explanation.value = item.explanation || ''; form.elements.answer_index.value = String(item.answer_index || 0); form.elements.is_published.checked = String(item.is_published) === '1'; form.elements.material_id.value = item.material_id ? String(item.material_id) : '';
      for (let i = 0; i < 4; i++) form.elements[`option${i}`].value = item.options?.[i] || '';
      form.scrollIntoView({ behavior: 'smooth', block: 'center' }); return;
    }
    const deleteQuestion = event.target.closest('[data-delete-question]');
    if (deleteQuestion) {
      if (confirm('Hapus contoh Bank Soal ini?')) { try { await adminAction('deleteQuestion', { id: Number(deleteQuestion.dataset.deleteQuestion) }); } catch (error) { toast(error.message); } }
      return;
    }
    const portfolioStatus = event.target.closest('[data-portfolio-status]');
    if (portfolioStatus) {
      try { await adminAction('portfolioStatus', { id: Number(portfolioStatus.dataset.id), status: portfolioStatus.dataset.portfolioStatus }); }
      catch (error) { toast(error.message); }
      return;
    }
    const deletePortfolio = event.target.closest('[data-delete-portfolio]');
    if (deletePortfolio) {
      if (confirm('Hapus kiriman hasil karya ini secara permanen?')) { try { await adminAction('deletePortfolio', { id: Number(deletePortfolio.dataset.deletePortfolio) }); } catch (error) { toast(error.message); } }
    }
  });

  $('#adminProgramForm')?.addEventListener('submit', async event => {
    event.preventDefault(); const form = event.currentTarget;
    try {
      await adminAction('saveProgram', { id: Number(form.elements.id.value || 0), grade: form.elements.grade.value, name: form.elements.name.value });
      form.reset(); form.elements.id.value = '';
    } catch (error) { toast(error.message); }
  });
  $('#adminSubjectForm')?.addEventListener('submit', async event => {
    event.preventDefault(); const form = event.currentTarget;
    try {
      await adminAction('saveSubject', { id: Number(form.elements.id.value || 0), program_id: Number(form.elements.program_id.value), name: form.elements.name.value });
      form.reset(); form.elements.id.value = '';
    } catch (error) { toast(error.message); }
  });
  $('#adminMaterialForm')?.addEventListener('submit', async event => {
    event.preventDefault(); const form = event.currentTarget;
    try {
      await adminAction('saveMaterial', {
        id: Number(form.elements.id.value || 0), subject_id: Number(selectedAdminSubjectId()), title: form.elements.title.value,
        description: form.elements.description.value, url: form.elements.url.value, is_published: form.elements.is_published.checked
      });
      form.reset(); form.elements.id.value = ''; form.elements.is_published.checked = true;
    } catch (error) { toast(error.message); }
  });
  $('#adminQuestionForm')?.addEventListener('submit', async event => {
    event.preventDefault(); const form = event.currentTarget;
    const rawOptions = [0, 1, 2, 3].map(i => form.elements[`option${i}`].value.trim());
    while (rawOptions.length && !rawOptions[rawOptions.length - 1]) rawOptions.pop();
    if (rawOptions.some(option => !option)) { toast('Isi pilihan jawaban secara berurutan tanpa melewati huruf.'); return; }
    const options = rawOptions;
    if (Number(form.elements.answer_index.value) >= options.length) { toast('Kunci jawaban harus sesuai dengan jumlah pilihan yang diisi.'); return; }
    try {
      await adminAction('saveQuestion', {
        id: Number(form.elements.id.value || 0), subject_id: Number(selectedAdminSubjectId()), material_id: Number(form.elements.material_id.value), question: form.elements.question.value,
        options, answer_index: Number(form.elements.answer_index.value), explanation: form.elements.explanation.value,
        is_published: form.elements.is_published.checked
      });
      form.reset(); form.elements.id.value = ''; form.elements.is_published.checked = true;
    } catch (error) { toast(error.message); }
  });
  $('#resetMaterialForm')?.addEventListener('click', () => { const f = $('#adminMaterialForm'); f.reset(); f.elements.id.value = ''; f.elements.is_published.checked = true; });
  $('#resetQuestionForm')?.addEventListener('click', () => { const f = $('#adminQuestionForm'); f.reset(); f.elements.id.value = ''; f.elements.is_published.checked = true; });

  // Initial page state and data retrieval. Internal navigation is recorded in browser history,
  // so Back/Forward restores the previous page and its last selected view without rebuilding the layout.
  renderGlossary();
  $('#menuToggle')?.setAttribute('aria-expanded', String(!isMobile()));
  const initialHistoryState = readViewState(history.state);
  if (initialHistoryState) {
    state.pendingHistoryRestore = initialHistoryState;
    state.selectedResourceMode = validResourceModes.includes(initialHistoryState.reference?.resourceMode) ? initialHistoryState.reference.resourceMode : 'materi';
    state.selectedAdminMode = initialHistoryState.adminMode === 'bankSoal' ? 'bankSoal' : 'materi';
    state.pendingAdminSubjectId = String(initialHistoryState.adminSubjectId || '');
    state.pendingAdminProgramId = String(initialHistoryState.adminProgramId || '');
    navigate(initialHistoryState.page, { fromHistory: true, scroll: false });
    if (typeof initialHistoryState.sidebarCollapsed === 'boolean') {
      document.body.classList.toggle('sidebar-collapsed', initialHistoryState.sidebarCollapsed && !isMobile());
    }
    if (initialHistoryState.scrollY) window.requestAnimationFrame(() => window.scrollTo({ top: Math.max(0, Number(initialHistoryState.scrollY) || 0), behavior: 'auto' }));
  } else {
    navigate('home', { fromHistory: true, scroll: false });
    persistViewState();
  }
  loadPublicData();
})();
