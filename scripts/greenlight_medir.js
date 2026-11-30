// Medicao passiva no Greenlight (via porta de debug): conta eventos do mouse, envios do canal de input
// e o intervalo entre quadros de video. So le; nao muda nada do jogo. Rodar "instalar" e depois "ler".
(() => {
  const acao = window.__acao || 'ler';
  if (acao === 'instalar') {
    if (window.__m && window.__m.v === 2) return 'ja instalado';
    const m = window.__m = { v: 2, t0: performance.now(), raw: 0, move: 0, envios: [], ultEnvio: 0, quadros: [], ultQuadro: 0, video: false };
    addEventListener('pointerrawupdate', () => m.raw++, true);
    addEventListener('pointermove', () => m.move++, true);
    // pega a conexao WebRTC do Greenlight na proxima vez que ele pedir estatisticas (ele faz isso a cada ~33 ms)
    const stats0 = RTCPeerConnection.prototype.getStats;
    RTCPeerConnection.prototype.getStats = function () { if (!window.__pc) window.__pc = this; return stats0.apply(this, arguments); };
    m.rtc0 = null;
    const enviar = RTCDataChannel.prototype.send;
    RTCDataChannel.prototype.send = function (d) {
      if (this.label === 'input') { const t = performance.now(); if (m.ultEnvio) m.envios.push(t - m.ultEnvio); m.ultEnvio = t; if (m.envios.length > 20000) m.envios.shift(); }
      return enviar.apply(this, arguments);
    };
    const ligarVideo = () => {
      const v = document.querySelector('video');
      if (!v || !v.requestVideoFrameCallback) return setTimeout(ligarVideo, 1000);
      m.video = true;
      m.atraso = []; m.proc = [];
      const cb = (agora, meta) => {
        if (m.ultQuadro) m.quadros.push(agora - m.ultQuadro); m.ultQuadro = agora; if (m.quadros.length > 10000) m.quadros.shift();
        // atraso do video dentro do PC: da chegada do quadro pela rede ate a hora prevista na tela (buffer + decodificacao + composicao)
        if (meta && meta.receiveTime && meta.expectedDisplayTime) { m.atraso.push(meta.expectedDisplayTime - meta.receiveTime); if (m.atraso.length > 10000) m.atraso.shift(); }
        if (meta && meta.processingDuration != null) { m.proc.push(meta.processingDuration * 1000); if (m.proc.length > 10000) m.proc.shift(); }
        v.requestVideoFrameCallback(cb);
      };
      v.requestVideoFrameCallback(cb);
    };
    ligarVideo();
    return 'instalado';
  }
  const m = window.__m; if (!m) return 'nao instalado';
  if (acao === 'qualidade') {   // assincrono: le o inbound-rtp de video e compara com a leitura anterior (bitrate no intervalo)
    const pc = window.__pc; if (!pc) return Promise.resolve('conexao WebRTC ainda nao capturada: espere alguns segundos no jogo');
    return pc.getStats().then((r) => {
      let v = null, codec = null; const all = {}; r.forEach((s) => { all[s.id] = s; if (s.type === 'inbound-rtp' && s.kind === 'video') v = s; });
      if (!v) return 'sem video recebido';
      if (v.codecId && all[v.codecId]) codec = all[v.codecId];
      const agora = { t: v.timestamp, bytes: v.bytesReceived, quadros: v.framesDecoded, perdidosPac: v.packetsLost, descartados: v.framesDropped };
      const a = m.rtc0; m.rtc0 = agora;
      const dt = a ? (agora.t - a.t) / 1000 : 0;
      return JSON.stringify({
        resolucao: v.frameWidth + 'x' + v.frameHeight, fps: v.framesPerSecond,
        bitrate_mbps_no_intervalo: a && dt > 0 ? +((agora.bytes - a.bytes) * 8 / dt / 1e6).toFixed(2) : 'primeira leitura (leia de novo depois de jogar)',
        segundos_do_intervalo: a ? +dt.toFixed(1) : 0,
        codec: codec ? codec.mimeType + ' ' + (codec.sdpFmtpLine || '') : null,
        decodificador: v.decoderImplementation, eficiente: v.powerEfficientDecoder,
        pacotes_perdidos_intervalo: a ? agora.perdidosPac - a.perdidosPac : null, quadros_descartados_intervalo: a ? agora.descartados - a.descartados : null,
        jitter_ms: v.jitter != null ? +(v.jitter * 1000).toFixed(1) : null,
        buffer_jitter_ms: v.jitterBufferEmittedCount ? +(v.jitterBufferDelay / v.jitterBufferEmittedCount * 1000).toFixed(1) : null,
        cas_ligado: !!document.getElementById('gl_cas') && document.getElementById('gl_cas').style.display !== 'none'
      });
    });
  }
  const seg = (performance.now() - m.t0) / 1000;
  const est = (a) => { if (!a.length) return null; const s = [...a].sort((x, y) => x - y); const p = (q) => s[Math.min(s.length - 1, Math.floor(q * s.length))];
    return { n: a.length, media: +(a.reduce((x, y) => x + y, 0) / a.length).toFixed(2), p50: +p(0.5).toFixed(2), p95: +p(0.95).toFixed(2), p99: +p(0.99).toFixed(2), max: +s[s.length - 1].toFixed(1) }; };
  const q = m.quadros;
  const v = document.querySelector('video'); const qual = v && v.getVideoPlaybackQuality ? v.getVideoPlaybackQuality() : null;
  const ls = (k) => { try { return localStorage.getItem(k); } catch (e) { return null; } };
  const cas = window.__glCasStat || null;
  const res = JSON.stringify({
    segundos: +seg.toFixed(1),
    nitidez_F10: ls('gl_cas_off') === '1' ? 'desligada' : 'ligada nivel ' + ((+ls('gl_cas_nivel') || 0) + 1),
    video_suave_F9_ms: [0, 20, 40, 60][+ls('gl_jb_nivel') || 0],
    atraso_video_ms: est(m.atraso || []), decodificacao_ms: est(m.proc || []),
    nitidez_custo_ms: cas && cas.n ? { quadros: cas.n, media: +(cas.soma / cas.n).toFixed(2), max: +cas.max.toFixed(1), intervalos_acima_25ms: cas.longos || 0 } : null,
    mouse_por_seg: { raw: +(m.raw / seg).toFixed(0), move: +(m.move / seg).toFixed(0) },
    envio_input_ms: est(m.envios),
    quadro_video_ms: est(q),
    quadros_acima_25ms: q.filter((x) => x > 25).length,
    quadros_acima_40ms: q.filter((x) => x > 40).length,
    video_perdidos: qual ? qual.droppedVideoFrames : null, video_total: qual ? qual.totalVideoFrames : null
  });
  if (acao === 'ler_zerar') {   // a proxima leitura cobre so o proprio intervalo
    m.t0 = performance.now(); m.raw = 0; m.move = 0; m.envios = []; m.quadros = []; m.atraso = []; m.proc = [];
    if (window.__glCasStat) window.__glCasStat = { n: 0, soma: 0, max: 0 };
  }
  return res;
})()
