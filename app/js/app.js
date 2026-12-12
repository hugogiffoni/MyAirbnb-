// MyAirbnb — pequenos comportamentos da interface

// Pede confirmação antes de submeter formulários marcados com data-confirmar
document.querySelectorAll('form[data-confirmar]').forEach(function (f) {
  f.addEventListener('submit', function (e) {
    if (!window.confirm(f.dataset.confirmar)) e.preventDefault();
  });
});

// Cálculo do custo estimado de uma reserva (preço mensal × dias / 30)
(function () {
  var ci = document.getElementById('check_in'), co = document.getElementById('check_out');
  var preco = document.getElementById('preco_acordado'), imovel = document.getElementById('id_imovel');
  var saida = document.getElementById('custo_estimado');
  if (!ci || !co || !saida) return;
  function precoBase() {
    if (preco && preco.value) return parseFloat(preco.value);
    if (imovel && imovel.selectedOptions[0]) return parseFloat(imovel.selectedOptions[0].dataset.preco || 0);
    return 0;
  }
  function calcular() {
    var a = new Date(ci.value), b = new Date(co.value), p = precoBase();
    if (isNaN(a) || isNaN(b) || b <= a || !p) { saida.textContent = '—'; return; }
    var dias = Math.round((b - a) / 86400000);
    saida.textContent = dias + ' dias · ' + (p * dias / 30).toFixed(2).replace('.', ',') + ' €';
  }
  [ci, co, preco, imovel].forEach(function (el) { if (el) el.addEventListener('input', calcular); });
  calcular();
})();
