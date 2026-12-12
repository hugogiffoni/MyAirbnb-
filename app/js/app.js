// MyAirbnb — pede confirmação antes de submeter formulários marcados com data-confirmar
document.querySelectorAll('form[data-confirmar]').forEach(function (f) {
  f.addEventListener('submit', function (e) {
    if (!window.confirm(f.dataset.confirmar)) e.preventDefault();
  });
});
