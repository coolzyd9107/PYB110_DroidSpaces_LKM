/* DroidSpaces LKM · PYB110 WebUI
 * Vanilla JS, no network access. All system work goes through webui-api.sh.
 */
(() => {
  'use strict';

  const API = '/data/adb/modules/droidspaces_lkm/webui-api.sh';
  const STORE_LANG = 'droidspaces_lkm_lang';

  const I18N = {
    zh: {
      language: '语言',
      status: '运行状态',
      kernel: '内核',
      device: '机型',
      modulesShort: '模块',
      runtime: '运行组件',
      modules: '内核模块',
      settings: '设置',
      config: '运行配置',
      local: '本地',
      guardTitle: '环境不匹配',
      load: '加载模块',
      refresh: '刷新状态',
      devtmpfs: 'devtmpfs',
      registered: '已注册',
      notRegistered: '未注册',
      autoload: '开机自动加载',
      autoloadDesc: '关闭时只在 WebUI 里手动加载。',
      userns: '兼容 user namespace',
      usernsDesc: 'Droidspaces 沙箱检测需要；不是真正的 uid 隔离。',
      probe: 'devtmpfs 模式',
      probeDesc: '默认仅注册 devtmpfs 文件系统；正常模式会挂载并安装设备 hook。',
      probe0: '正常',
      probe1: '探测',
      probe2: '仅注册',
      probe0Desc: '挂载并安装设备 hook。',
      probe1Desc: '挂载后打印信息并卸载。',
      probe2Desc: '只注册文件系统，不改内核 text。',
      copy: '复制',
      copied: '已复制',
      copyFail: '复制失败',
      moduleNames: {
        droid_lkm: '命名空间核心',
        droid_lkm_misc: '设备与兼容层',
        macvlan: '容器网络',
        ip6table_nat: 'IPv6 NAT'
      },
      moduleDesc: {
        droid_lkm: 'droid_lkm · PID / IPC / UTS',
        droid_lkm_misc: 'droid_lkm_misc · devtmpfs',
        macvlan: 'macvlan · 独立 MAC / IP',
        ip6table_nat: 'ip6table_nat · IPv6 NAT'
      },
      hook: '设备节点 hook',
      hookDesc: '关闭更稳；除非排障，保持关闭。',
      configHint: '修改会写入 /data/adb/droidspaces-lkm/config.toml；部分选项需重新加载或重启生效。',
      diagnostics: '诊断',
      tools: '工具',
      check: '运行 Droidspaces 检查',
      checkDesc: '执行 droidspaces check 并显示原始输出。',
      logs: '查看加载日志',
      logsDesc: '最近的内核模块加载记录。',
      diag: '导出诊断',
      diagDesc: '生成诊断文件并复制到 Download。',
      footer: '本地 WebUI · 不联网',
      close: '关闭',
      statusChecking: '检查中…',
      statusOk: '已就绪',
      statusPartial: '部分加载',
      statusOff: '未加载',
      statusDisabled: '已禁用',
      statusUnknown: '未知状态',
      detailChecking: '正在读取模块状态…',
      detailOk: '4/4 模块已加载 · devtmpfs 已注册',
      detailPartial: '{0}/{1} 个模块已加载；devtmpfs {2}。',
      detailOff: '模块尚未加载。点“加载模块”开始。',
      detailDisabled: '模块已被禁用，请在管理器里启用后重启。',
      detailUnknown: '无法读取模块状态。',
      detailGuard: '当前环境与目标不一致，加载器会拒绝。',
      guardKernel: '当前内核不是 6.18.21。',
      guardDevice: '当前机型不是 PYB110。',
      guardHint: '如已确认兼容，可在 config.toml 里设置 allow_any_*。',
      loaded: '已加载',
      notLoaded: '未加载',
      toastLoaded: '模块已就绪',
      toastPartial: '部分模块未加载，已打开日志',
      toastLoadFail: '加载命令执行失败',
      toastSaved: '配置已保存',
      toastSaveFail: '保存失败',
      toastReload: '需重新加载或重启后生效',
      toastDiag: '诊断已生成',
      busyLoad: '正在加载模块…',
      busyCheck: '正在运行检查…',
      busyDiag: '正在生成诊断…',
      sheetLog: '加载日志',
      sheetCheck: 'Droidspaces 检查',
      sheetDiag: '诊断输出',
      logEmpty: '暂无日志',
      noConnection: '未连接',
      noApi: '请从 KernelSU / BakaSU 的模块 WebUI 打开此页面。',
      apiFail: '无法执行模块命令。请确认模块已启用。',
      checkFail: '检查命令执行失败',
      diagFail: '诊断生成失败',
      version: '版本'
    },
    en: {
      language: 'Language',
      status: 'Status',
      kernel: 'Kernel',
      device: 'Device',
      modulesShort: 'Modules',
      runtime: 'Runtime',
      modules: 'Kernel modules',
      settings: 'Settings',
      config: 'Runtime config',
      local: 'Local',
      guardTitle: 'Environment mismatch',
      load: 'Load modules',
      refresh: 'Refresh status',
      devtmpfs: 'devtmpfs',
      registered: 'registered',
      notRegistered: 'not registered',
      autoload: 'Load on boot',
      autoloadDesc: 'When off, load manually from this WebUI.',
      userns: 'Compatibility user namespace',
      usernsDesc: 'Needed by the Droidspaces sandbox probe; not real uid isolation.',
      probe: 'devtmpfs mode',
      probeDesc: 'Default: register the devtmpfs filesystem only. Normal mounts and installs device hooks.',
      probe0: 'Normal',
      probe1: 'Probe',
      probe2: 'Register only',
      probe0Desc: 'Mount and install device hooks.',
      probe1Desc: 'Mount, print information, then unmount.',
      probe2Desc: 'Register the filesystem only; no kernel text changes.',
      copy: 'Copy',
      copied: 'Copied',
      copyFail: 'Copy failed',
      moduleNames: {
        droid_lkm: 'Namespace core',
        droid_lkm_misc: 'Device & compat',
        macvlan: 'Container network',
        ip6table_nat: 'IPv6 NAT'
      },
      moduleDesc: {
        droid_lkm: 'droid_lkm · PID / IPC / UTS',
        droid_lkm_misc: 'droid_lkm_misc · devtmpfs',
        macvlan: 'macvlan · isolated MAC / IP',
        ip6table_nat: 'ip6table_nat · IPv6 NAT'
      },
      hook: 'Device node hook',
      hookDesc: 'Keep off for stability; enable only while debugging.',
      configHint: 'Changes go to /data/adb/droidspaces-lkm/config.toml; some need a reload or reboot.',
      diagnostics: 'Diagnostics',
      tools: 'Tools',
      check: 'Run Droidspaces check',
      checkDesc: 'Run droidspaces check and show the raw output.',
      logs: 'View load log',
      logsDesc: 'Recent kernel module load records.',
      diag: 'Export diagnostics',
      diagDesc: 'Generate a report and copy it to Download.',
      footer: 'Local WebUI · offline',
      close: 'Close',
      statusChecking: 'Checking…',
      statusOk: 'Ready',
      statusPartial: 'Partial',
      statusOff: 'Not loaded',
      statusDisabled: 'Disabled',
      statusUnknown: 'Unknown',
      detailChecking: 'Reading module state…',
      detailOk: 'All 4 modules are loaded and devtmpfs is registered.',
      detailPartial: '{0}/{1} modules loaded; devtmpfs {2}.',
      detailOff: 'Modules are not loaded yet. Tap Load modules.',
      detailDisabled: 'The module is disabled. Enable it in the manager, then reboot.',
      detailUnknown: 'Unable to read module state.',
      detailGuard: 'This environment does not match the target; the loader will refuse.',
      guardKernel: 'The running kernel is not 6.18.21.',
      guardDevice: 'This device is not PYB110.',
      guardHint: 'If compatibility is confirmed, set allow_any_* in config.toml.',
      loaded: 'Loaded',
      notLoaded: 'Off',
      toastLoaded: 'Modules are ready',
      toastPartial: 'Some modules failed; log opened',
      toastLoadFail: 'Load command failed',
      toastSaved: 'Saved',
      toastSaveFail: 'Save failed',
      toastReload: 'Reload or reboot to apply',
      toastDiag: 'Diagnostics generated',
      busyLoad: 'Loading modules…',
      busyCheck: 'Running check…',
      busyDiag: 'Generating report…',
      sheetLog: 'Load log',
      sheetCheck: 'Droidspaces check',
      sheetDiag: 'Diagnostics',
      logEmpty: 'No log entries',
      noConnection: 'Not connected',
      noApi: 'Open this page from the KernelSU / BakaSU module WebUI.',
      apiFail: 'Cannot run module commands. Make sure the module is enabled.',
      checkFail: 'Check command failed',
      diagFail: 'Diagnostics failed',
      version: 'Version'
    }
  };

  const MODULES = [
    { id: 'droid_lkm', icon: 'i-cube' },
    { id: 'droid_lkm_misc', icon: 'i-layers' },
    { id: 'macvlan', icon: 'i-network' },
    { id: 'ip6table_nat', icon: 'i-globe' }
  ];

  const state = {
    lang: 'zh',
    data: null,
    loading: true,
    busy: false,
    error: null,
    sheetOpen: false
  };

  const $ = (sel, root = document) => root.querySelector(sel);
  const $$ = (sel, root = document) => Array.from(root.querySelectorAll(sel));

  function readStore(key) {
    try { return localStorage.getItem(key); } catch (_) { return null; }
  }

  function writeStore(key, value) {
    try { localStorage.setItem(key, value); } catch (_) { /* private mode */ }
  }

  function t(key) {
    const table = I18N[state.lang] || I18N.zh;
    const fallback = I18N.zh;
    let value = table[key];
    if (value === undefined) value = fallback[key];
    if (value === undefined) return key;
    if (typeof value === 'string' && arguments.length > 1) {
      for (let i = 1; i < arguments.length; i += 1) {
        value = value.replace(new RegExp('\\{' + (i - 1) + '\\}', 'g'), String(arguments[i]));
      }
    }
    return value;
  }


  function getKsu() {
    const candidates = [];
    try { candidates.push(window.ksu); } catch (_) { /* ignore */ }
    try { candidates.push(window.parent && window.parent.ksu); } catch (_) { /* ignore */ }
    try { candidates.push(window.top && window.top.ksu); } catch (_) { /* ignore */ }
    for (const candidate of candidates) {
      if (candidate && typeof candidate.exec === 'function') return candidate;
    }
    return null;
  }

  let execCounter = 0;

  function normalizeExec(result) {
    if (result === undefined || result === null) return { errno: 0, stdout: '', stderr: '' };
    if (typeof result === 'string') return { errno: 0, stdout: result, stderr: '' };
    return {
      errno: Number(result.errno ?? result.code ?? 0),
      stdout: String(result.stdout ?? result.output ?? result.out ?? ''),
      stderr: String(result.stderr ?? '')
    };
  }

  // KernelSU's native bridge is callback based:
  //   ksu.exec(command, optionsJson, callbackName)
  // The npm wrapper turns it into a Promise. Some managers expose a
  // Promise-returning exec directly. Support both without bundling npm.
  function execKsu(api, command) {
    return new Promise((resolve, reject) => {
      let settled = false;
      let timer = 0;
      const callbackName = '__dsh_exec_' + Date.now() + '_' + (execCounter++);
      const cleanup = () => {
        try { delete window[callbackName]; } catch (_) { /* ignore */ }
        window.clearTimeout(timer);
      };
      const finish = (result) => {
        if (settled) return;
        settled = true;
        cleanup();
        resolve(normalizeExec(result));
      };
      const fail = (error) => {
        if (settled) return;
        settled = true;
        cleanup();
        reject(error);
      };

      window[callbackName] = (errno, stdout, stderr) => {
        finish({ errno, stdout, stderr });
      };

      let returned;
      try {
        returned = api.exec(command, '{}', callbackName);
      } catch (error) {
        fail(error);
        return;
      }

      if (returned && typeof returned.then === 'function') {
        returned.then(finish).catch(fail);
      } else if (typeof returned === 'string') {
        finish(returned);
      } else if (returned && typeof returned === 'object') {
        finish(returned);
      }

      timer = window.setTimeout(() => fail(new Error('EXEC_TIMEOUT')), 90000);
    });
  }

  async function sh(args) {
    const api = getKsu();
    if (!api) throw new Error('NO_API');
    const cmd = ['sh', API].concat(args.map(shellQuote)).join(' ');
    const result = await execKsu(api, cmd);
    if (result.errno && !result.stdout) {
      throw new Error(result.stderr || ('EXEC_' + result.errno));
    }
    return result.stdout + (result.stderr ? (result.stdout ? '\n' : '') + result.stderr : '');
  }

  function shellQuote(value) {
    return "'" + String(value).replace(/'/g, "'\\''") + "'";
  }

  function parseKV(text) {
    const result = {};
    String(text || '').split(/\r?\n/).forEach((line) => {
      const at = line.indexOf('=');
      if (at <= 0) return;
      result[line.slice(0, at).trim()] = line.slice(at + 1).trim();
    });
    return result;
  }

  function stripAnsi(text) {
    return String(text || '')
      .replace(/\x1B\[[0-?]*[ -/]*[@-~]/g, '')
      .replace(/\[[0-9;]*m/g, '')
      .replace(/\r/g, '');
  }

  function buildModules() {
    const grid = $('#moduleGrid');
    if (!grid) return;
    grid.innerHTML = MODULES.map((mod) => `
      <div class="row module-row" data-module="${mod.id}">
        <svg class="icon row-icon"><use href="#${mod.icon}"/></svg>
        <div class="row-copy">
          <span class="row-title" data-module-name="${mod.id}"></span>
          <span class="row-desc" data-module-desc="${mod.id}"></span>
        </div>
        <span class="row-status"><span class="dot"></span><span class="state-text"></span></span>
      </div>
    `).join('');
    updateModuleText();
  }

  function moduleName(id) {
    const names = (I18N[state.lang] || I18N.zh).moduleNames || {};
    return names[id] || id;
  }

  function moduleDesc(id) {
    const descs = (I18N[state.lang] || I18N.zh).moduleDesc || {};
    return descs[id] || id;
  }

  function updateModuleText() {
    $$('[data-module-name]').forEach((el) => {
      el.textContent = moduleName(el.dataset.moduleName);
    });
    $$('[data-module-desc]').forEach((el) => {
      el.textContent = moduleDesc(el.dataset.moduleDesc);
    });
  }

  function setBeacon(kind) {
    const beacon = $('#statusBeacon');
    if (beacon) beacon.className = 'beacon is-' + kind;
  }

  function renderLoading() {
    setBeacon('checking');
    $('#statusTitle').textContent = t('statusChecking');
    $('#statusText').textContent = t('detailChecking');
    $('#statusPill').textContent = '0/4';
    $('#metaKernel').textContent = '—';
    $('#metaDevice').textContent = 'PYB110';
    $('#metaVersion').textContent = '—';
  }

  function renderGuard(data) {
    const warn = $('#guardWarn');
    if (!warn) return;
    const messages = [];
    if (data.target_kernel === '0' && data.allow_any_kernel !== '1') {
      messages.push(t('guardKernel'));
    }
    if (data.target_device === '0' && data.allow_any_device !== '1') {
      messages.push(t('guardDevice'));
    }
    if (!messages.length) {
      warn.hidden = true;
      return;
    }
    warn.hidden = false;
    $('#guardText').textContent = messages.join(' ') + ' ' + t('guardHint');
  }

  function renderModules(data) {
    const loaded = String(data.loaded || '').split(/\s+/).filter(Boolean);
    updateModuleText();
    $$('.module-row').forEach((row) => {
      const id = row.dataset.module;
      const on = loaded.includes(id);
      row.classList.toggle('is-on', on);
      const stateText = $('.state-text', row);
      if (stateText) stateText.textContent = on ? t('loaded') : t('notLoaded');
    });
  }

  function setSwitch(sel, value) {
    const button = $(sel);
    if (!button) return;
    button.setAttribute('aria-checked', value ? 'true' : 'false');
  }

  function setProbeValue(value) {
    const current = String(value);
    $('#probeValue').textContent = current === '1' ? t('probe1')
      : current === '2' ? t('probe2') : t('probe0');
    $$('#probeChoices .choice').forEach((choice) => {
      choice.classList.toggle('active', choice.dataset.value === current);
    });
  }

  function render() {
    if (state.loading) {
      renderLoading();
      return;
    }

    if (!state.data) {
      setBeacon('off');
      $('#statusTitle').textContent = t('noConnection');
      $('#statusText').textContent = state.error && state.error.message === 'NO_API'
        ? t('noApi') : t('apiFail');
      $('#statusPill').textContent = '0/4';
      $('#metaKernel').textContent = '—';
      $('#metaDevice').textContent = 'PYB110';
      $('#metaVersion').textContent = '—';
      $('#versionText').textContent = '—';
      $('#guardWarn').hidden = true;
      $('#loadBtn').disabled = true;
      $('#devtmpfsChip').classList.remove('is-on');
      return;
    }

    const data = state.data;
    const status = data.status || 'off';
    const total = Number(data.total || 4);
    const count = Number(data.loaded_count || 0);

    const statusKey = {
      ok: 'statusOk',
      partial: 'statusPartial',
      off: 'statusOff',
      disabled: 'statusDisabled'
    }[status] || 'statusUnknown';
    setBeacon(status);
    $('#statusPill').textContent = count + '/' + total;
    $('#statusTitle').textContent = t(statusKey);

    if (status === 'ok') {
      $('#statusText').textContent = t('detailOk');
    } else if (status === 'partial') {
      const dev = data.devtmpfs === '1' ? t('registered') : t('notRegistered');
      $('#statusText').textContent = t('detailPartial', count, total, dev);
    } else if (status === 'disabled') {
      $('#statusText').textContent = t('detailDisabled');
    } else {
      $('#statusText').textContent = t('detailOff');
    }

    if ((data.target_kernel === '0' || data.target_device === '0')
        && data.allow_any_kernel !== '1' && data.allow_any_device !== '1') {
      $('#statusText').textContent += ' ' + t('detailGuard');
    }

    const kernel = String(data.kernel || '');
    $('#metaKernel').textContent = kernel.split('-')[0] || '—';
    $('#metaKernel').title = kernel;
    $('#topKernel').textContent = kernel.split('-')[0] || '6.18.21';
    const device = String(data.device || '');
    $('#metaDevice').textContent = device.includes('PYB110') ? 'PYB110' : (device.split(/\s+/)[0] || '—');
    $('#metaDevice').title = device;
    $('#metaVersion').textContent = data.version || '—';
    $('#versionText').textContent = data.version || '—';

    const devChip = $('#devtmpfsChip');
    if (devChip) devChip.classList.toggle('is-on', data.devtmpfs === '1');

    renderModules(data);
    renderGuard(data);

    setSwitch('#swAutoload', data.autoload === '1');
    setSwitch('#swUserns', data.userns_any === '1');
    setSwitch('#swHook', data.devtmpfs_hook === '1');
    setProbeValue(data.devtmpfs_probe || '0');

    $('#loadBtn').disabled = state.busy || !getKsu();
    $('#refreshBtn').disabled = state.busy;
    $$('.switch, #probeRow').forEach((el) => {
      el.disabled = state.busy || !getKsu();
    });
    $$('.tool-row').forEach((el) => {
      el.disabled = state.busy || !getKsu();
    });
  }

  async function loadStatus(silent = false) {
    if (!silent) {
      state.loading = true;
      state.error = null;
      render();
    }
    try {
      const text = await sh(['status']);
      const data = parseKV(text);
      if (!data.status) throw new Error('BAD_STATUS');
      state.data = data;
      state.error = null;
    } catch (error) {
      state.data = null;
      state.error = error;
    } finally {
      state.loading = false;
      render();
      requestAnimationFrame(syncChrome);
    }
  }

  function setBusy(on, text) {
    state.busy = on;
    const overlay = $('#busy');
    if (overlay) overlay.hidden = !on;
    if (text) $('#busyText').textContent = text;
    render();
  }

  let toastTimer = 0;
  function toast(message) {
    const bar = $('#snackbar');
    if (!bar) return;
    bar.textContent = message;
    bar.classList.add('show');
    window.clearTimeout(toastTimer);
    toastTimer = window.setTimeout(() => bar.classList.remove('show'), 2800);
  }

  function openSheet(title, text, mode = 'text') {
    const sheet = $('#sheet');
    const backdrop = $('#sheetBackdrop');
    if (!sheet || !backdrop) return;
    const choiceMode = mode === 'choices';
    $('#sheetTitle').textContent = title;
    $('#sheetBody').hidden = choiceMode;
    $('#sheetActions').hidden = choiceMode;
    $('#probeChoices').hidden = !choiceMode;
    if (!choiceMode) $('#sheetBody').textContent = text || t('logEmpty');
    state.sheetMode = mode;
    sheet.hidden = false;
    backdrop.hidden = false;
    state.sheetOpen = true;
    document.documentElement.classList.add('modal-open');
    document.body.classList.add('modal-open');
    requestAnimationFrame(() => {
      sheet.classList.add('open');
      backdrop.classList.add('show');
    });
  }

  function openProbeSheet() {
    if (state.busy) return;
    const value = state.data ? state.data.devtmpfs_probe : '0';
    setProbeValue(value || '0');
    openSheet(t('probe'), '', 'choices');
  }

  async function copySheet() {
    const text = $('#sheetBody').textContent || '';
    if (!text) return;
    try {
      if (navigator.clipboard && navigator.clipboard.writeText) {
        await navigator.clipboard.writeText(text);
      } else {
        const area = document.createElement('textarea');
        area.value = text;
        area.style.position = 'fixed';
        area.style.opacity = '0';
        document.body.appendChild(area);
        area.focus();
        area.select();
        document.execCommand('copy');
        area.remove();
      }
      toast(t('copied'));
    } catch (_) {
      toast(t('copyFail'));
    }
  }

  function closeSheet() {
    const sheet = $('#sheet');
    const backdrop = $('#sheetBackdrop');
    if (!sheet || !backdrop) return;
    sheet.classList.remove('open');
    backdrop.classList.remove('show');
    state.sheetOpen = false;
    document.documentElement.classList.remove('modal-open');
    document.body.classList.remove('modal-open');
    window.setTimeout(() => {
      if (state.sheetOpen) return;
      sheet.hidden = true;
      backdrop.hidden = true;
    }, 340);
  }

  async function saveConfig(key, value) {
    try {
      const out = await sh(['set', key, value]);
      const result = parseKV(out);
      if (result.error || result.ok !== '1') throw new Error(result.error || 'SET_FAILED');
      toast(t('toastSaved'));
      const reload = key !== 'AUTOLOAD';
      if (reload) {
        window.setTimeout(() => toast(t('toastReload')), 900);
      }
      await loadStatus(true);
      return true;
    } catch (_) {
      toast(t('toastSaveFail'));
      await loadStatus(true);
      return false;
    }
  }

  async function loadModules() {
    if (state.busy) return;
    setBusy(true, t('busyLoad'));
    try {
      const text = await sh(['load']);
      const data = parseKV(text);
      if (data.error) toast(data.error);
      if (data.status) {
        state.data = data;
        state.loading = false;
        render();
      } else {
        await loadStatus(true);
      }
      if (data.status === 'ok') {
        toast(t('toastLoaded'));
      } else {
        toast(t('toastPartial'));
        const log = await sh(['log', '140']);
        openSheet(t('sheetLog'), stripAnsi(log) || t('logEmpty'));
      }
    } catch (_) {
      toast(t('toastLoadFail'));
    } finally {
      setBusy(false);
    }
  }

  async function runCheck() {
    if (state.busy) return;
    setBusy(true, t('busyCheck'));
    try {
      const out = await sh(['check']);
      openSheet(t('sheetCheck'), stripAnsi(out) || t('logEmpty'));
    } catch (_) {
      toast(t('checkFail'));
    } finally {
      setBusy(false);
    }
  }

  async function showLog() {
    if (state.busy) return;
    try {
      const out = await sh(['log', '240']);
      openSheet(t('sheetLog'), stripAnsi(out) || t('logEmpty'));
    } catch (_) {
      toast(t('apiFail'));
    }
  }

  async function runDiagnostics() {
    if (state.busy) return;
    setBusy(true, t('busyDiag'));
    try {
      const out = await sh(['diag']);
      openSheet(t('sheetDiag'), stripAnsi(out) || t('logEmpty'));
      toast(t('toastDiag'));
    } catch (_) {
      toast(t('diagFail'));
    } finally {
      setBusy(false);
    }
  }

  function bind() {
    $('#loadBtn').addEventListener('click', loadModules);
    $('#refreshBtn').addEventListener('click', async () => {
      $('#refreshBtn').classList.add('spinning');
      await loadStatus(true);
      $('#refreshBtn').classList.remove('spinning');
    });
    $('#checkBtn').addEventListener('click', runCheck);
    $('#logBtn').addEventListener('click', showLog);
    $('#diagBtn').addEventListener('click', runDiagnostics);

    $('#swAutoload').addEventListener('click', () => {
      const next = $('#swAutoload').getAttribute('aria-checked') !== 'true';
      setSwitch('#swAutoload', next);
      saveConfig('AUTOLOAD', next ? '1' : '0');
    });

    $('#swUserns').addEventListener('click', () => {
      const next = $('#swUserns').getAttribute('aria-checked') !== 'true';
      setSwitch('#swUserns', next);
      saveConfig('USERNS_ANY', next ? '1' : '0');
    });

    $('#swHook').addEventListener('click', () => {
      const next = $('#swHook').getAttribute('aria-checked') !== 'true';
      setSwitch('#swHook', next);
      saveConfig('DEVTPFS_HOOK', next ? '1' : '0');
    });

    $('#probeRow').addEventListener('click', openProbeSheet);
    $$('#probeChoices .choice').forEach((choice) => {
      choice.addEventListener('click', async () => {
        const value = choice.dataset.value;
        setProbeValue(value);
        if (await saveConfig('DEVTPFS_PROBE', value)) closeSheet();
      });
    });

    $('#sheetCopy').addEventListener('click', copySheet);
    $('#sheetClose').addEventListener('click', closeSheet);
    $('#sheetBackdrop').addEventListener('click', closeSheet);
    document.addEventListener('keydown', (event) => {
      if (event.key === 'Escape' && state.sheetOpen) closeSheet();
    });

    $$('.lang-btn').forEach((button) => {
      button.addEventListener('click', () => {
        if (button.dataset.lang === state.lang) return;
        state.lang = button.dataset.lang;
        writeStore(STORE_LANG, state.lang);
        applyLang();
      });
    });

    document.addEventListener('visibilitychange', () => {
      if (!document.hidden && !state.busy) loadStatus(true);
    });
  }

  function applyLang() {
    document.documentElement.lang = state.lang === 'zh' ? 'zh-CN' : 'en';
    $$('.lang-btn').forEach((button) => {
      button.classList.toggle('active', button.dataset.lang === state.lang);
      button.setAttribute('aria-pressed', button.dataset.lang === state.lang ? 'true' : 'false');
    });
    $$('[data-i18n]').forEach((element) => {
      const key = element.dataset.i18n;
      const value = t(key);
      if (typeof value === 'string') element.textContent = value;
    });
    $$('[data-i18n-aria]').forEach((element) => {
      const key = element.dataset.i18nAria;
      const value = t(key);
      if (typeof value === 'string') element.setAttribute('aria-label', value);
    });
    $('#sheetClose').setAttribute('aria-label', t('close'));
    updateModuleText();
    render();
  }

  function syncChrome() {
    const metas = document.querySelectorAll('meta[name="theme-color"]');
    const bg = getComputedStyle(document.body).backgroundColor;
    if (!bg || bg === 'rgba(0, 0, 0, 0)' || bg === 'transparent') return;
    metas.forEach((meta) => meta.setAttribute('content', bg));
    const parts = bg.match(/\d+(?:\.\d+)?/g);
    if (parts && parts.length >= 3) {
      const [r, g, b] = parts.slice(0, 3).map(Number);
      const luminance = (0.2126 * r + 0.7152 * g + 0.0722 * b) / 255;
      document.documentElement.style.colorScheme = luminance < 0.5 ? 'dark' : 'light';
    }
  }

  function init() {
    const stored = readStore(STORE_LANG);
    const browser = String(navigator.language || '').toLowerCase();
    state.lang = stored === 'en' || stored === 'zh'
      ? stored
      : (browser.startsWith('zh') ? 'zh' : 'en');
    buildModules();
    bind();
    applyLang();
    loadStatus();
    requestAnimationFrame(syncChrome);
    window.addEventListener('load', syncChrome);
    window.setTimeout(syncChrome, 250);
    if (window.matchMedia) {
      const scheme = window.matchMedia('(prefers-color-scheme: dark)');
      if (scheme.addEventListener) scheme.addEventListener('change', syncChrome);
    }
  }

  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', init);
  } else {
    init();
  }
})();
