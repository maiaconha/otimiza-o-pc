// ==UserScript==
// @name         xCloud - sempre o site antigo (xbox.com/play)
// @namespace    otimizacaopc
// @version      1.0
// @description  Se o navegador cair em play.xbox.com (site novo em prévia), volta para www.xbox.com/pt-BR/play. Tem trava contra loop.
// @match        https://play.xbox.com/*
// @run-at       document-start
// @grant        none
// ==/UserScript==
(function () {
  'use strict';
  var DESTINO = 'https://www.xbox.com/pt-BR/play';
  var CHAVE = 'xcloud_antigo_redirs';
  var agora = Date.now();
  var lista = [];
  try { lista = JSON.parse(localStorage.getItem(CHAVE) || '[]'); } catch (e) {}
  lista = lista.filter(function (t) { return agora - t < 60000; });
  // Trava: se já redirecionou 3 vezes no último minuto, o servidor está forçando o site novo. Para e deixa a página carregar.
  if (lista.length >= 3) {
    console.warn('[xcloud_site_antigo] loop detectado, redirecionamento suspenso por 1 minuto');
    return;
  }
  lista.push(agora);
  try { localStorage.setItem(CHAVE, JSON.stringify(lista)); } catch (e) {}
  location.replace(DESTINO);
})();
