// Codigo de todas las paginas: menu, pie, idioma, sesion y carrito
const DR = { idioma: 'es', textos: {}, usuario: null };

function guardar(clave, valor) { try { localStorage.setItem(clave, valor); } catch (e) {} }
function leer(clave) { try { return localStorage.getItem(clave); } catch (e) { return null; } }

DR.idioma = leer('dr_idioma') === 'en' ? 'en' : 'es';

/* ---------- texto traducido ---------- */
function t(clave) { return DR.textos[clave] !== undefined ? DR.textos[clave] : clave; }

function formatoPrecio(n) {
  const loc = DR.idioma === 'en' ? 'en-US' : 'es-CR';
  return '₡' + new Intl.NumberFormat(loc, { maximumFractionDigits: 0 }).format(n);
}
function formatoFecha(s) {
  const d = new Date(String(s).replace(' ', 'T'));
  return isNaN(d) ? s : d.toLocaleDateString(DR.idioma === 'en' ? 'en-US' : 'es-CR', { year: 'numeric', month: 'short', day: 'numeric' });
}
function esc(s) { return $('<div>').text(s == null ? '' : s).html(); }

function aplicarTextos(raiz) {
  const $r = raiz ? $(raiz) : $(document);
  $r.find('[data-i18n]').each(function () { $(this).text(t($(this).data('i18n'))); });
  $r.find('[data-i18n-placeholder]').each(function () { $(this).attr('placeholder', t($(this).data('i18n-placeholder'))); });
  $r.find('[data-i18n-title]').each(function () { $(this).attr('title', t($(this).data('i18n-title'))); });
  $r.find('[data-cfg]').each(function () { $(this).text(t('cfg_' + $(this).data('cfg'))); });
}

function cargarTextos() {
  return $.getJSON('Controllers/traducciones.php', { idioma: DR.idioma }).then(function (r) {
    DR.textos = r.textos;
    document.documentElement.lang = DR.idioma;
  });
}

// ---------- menu pie ---------- 
function pagina() { return (location.pathname.split('/').pop() || 'index.html'); }

function armarMenu() {
  const u = DR.usuario;
  const enlace = (href, clave) =>
    `<li class="nav-item"><a class="nav-link ${pagina() === href ? 'active' : ''}" href="${href}" data-i18n="${clave}"></a></li>`;
  let items = enlace('index.html', 'nav_inicio') + enlace('acerca.html', 'nav_acerca') + enlace('productos.html', 'nav_productos') + enlace('contacto.html', 'nav_contacto');
  if (u && u.rol === 'cliente') items += enlace('pedidos.html', 'nav_pedidos');
  if (u && u.rol === 'administrador') items += enlace('admin.html', 'nav_admin');

  let cuenta;
  if (u) {
    cuenta = `<span class="navbar-text me-2"><span data-i18n="nav_hola"></span>, ${esc(u.nombre)}</span>
              <button class="btn btn-contorno btn-sm" id="btnSalir" data-i18n="nav_logout"></button>`;
  } else {
    cuenta = `<a class="btn btn-contorno btn-sm me-2" href="login.html" data-i18n="nav_login"></a>
              <a class="btn btn-rosa btn-sm" href="registro.html" data-i18n="nav_registro"></a>`;
  }
  const carrito = (!u || u.rol === 'cliente')
    ? `<button class="btn btn-contorno btn-sm position-relative me-2" id="btnCarrito" aria-label="Carrito">
         🛒 <span class="badge badge-carrito rounded-pill" id="contCarrito">0</span></button>` : '';

  $('#menu').html(`
    <nav class="navbar navbar-expand-lg navbar-dr sticky-top">
      <div class="container">
        <a class="navbar-brand" href="index.html">Dulce Rincón</a>
        <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#navPrincipal" aria-label="Menú">
          <span class="navbar-toggler-icon"></span></button>
        <div class="collapse navbar-collapse" id="navPrincipal">
          <ul class="navbar-nav me-auto">${items}</ul>
          <div class="d-flex align-items-center flex-wrap gap-2">
            <select class="form-select form-select-sm w-auto" id="selIdioma" aria-label="Idioma">
              <option value="es">Español</option><option value="en">English</option></select>
            ${carrito}${cuenta}
          </div>
        </div>
      </div>
    </nav>`);
  $('#selIdioma').val(DR.idioma).on('change', function () {
    guardar('dr_idioma', this.value);
    location.reload();
  });
  $('#btnSalir').on('click', function () {
    $.post('Controllers/logout.php').always(function () { location.href = 'index.html'; });
  });
  $('#btnCarrito').on('click', abrirCarrito);
  actualizarContador();
}

function armarPie() {
  $('#pie').html(`
    <footer class="pie"><div class="container">
      <div class="row g-4">
        <div class="col-12 col-md-4"><h5>Dulce Rincón</h5><p data-i18n="pie_nombre"></p></div>
        <div class="col-6 col-md-4"><h5 data-i18n="info_titulo"></h5>
          <p class="mb-1"><span data-i18n="lbl_telefono"></span>: <span data-cfg="telefono"></span></p>
          <p class="mb-1"><span data-i18n="lbl_correo"></span>: <span data-cfg="correo"></span></p></div>
        <div class="col-6 col-md-4"><h5 data-i18n="info_horario"></h5><p data-i18n="info_horario_valor"></p>
          <p class="mb-0" data-i18n="info_direccion_valor"></p></div>
      </div>
      <hr><p class="small mb-0" data-i18n="pie_aviso"></p>
    </div></footer>`);
}

// ---------- carrito (se guarda en el navegador hasta confirmar) ---------- 

function leerCarrito() { try { return JSON.parse(leer('dr_carrito')) || []; } catch (e) { return []; } }
function guardarCarrito(c) { guardar('dr_carrito', JSON.stringify(c)); actualizarContador(); }
function actualizarContador() {
  $('#contCarrito').text(leerCarrito().reduce((a, l) => a + l.cantidad, 0));
}
function agregarAlCarrito(prod) {
  const c = leerCarrito();
  const l = c.find(x => x.id === prod.id);
  if (l) { l.cantidad = Math.min(99, l.cantidad + 1); l.nombre = prod.nombre; l.precio = prod.precio; }
  else c.push({ id: prod.id, nombre: prod.nombre, precio: prod.precio, cantidad: 1 });
  guardarCarrito(c);
}

function abrirCarrito() {
  if (!$('#modalCarrito').length) {
    $('body').append(`
      <div class="modal fade" id="modalCarrito" tabindex="-1"><div class="modal-dialog modal-dialog-scrollable"><div class="modal-content">
        <div class="modal-header"><h5 class="modal-title" data-i18n="carrito_titulo"></h5>
          <button type="button" class="btn-close" data-bs-dismiss="modal"></button></div>
        <div class="modal-body">
          <div id="lineasCarrito"></div>
          <div class="d-flex justify-content-between fw-bold mt-3"><span data-i18n="carrito_total"></span><span id="totalCarrito"></span></div>
          <label class="form-label mt-3" for="notasPedido" data-i18n="carrito_notas"></label>
          <textarea class="form-control" id="notasPedido" rows="2" maxlength="255"></textarea>
          <div id="msgCarrito" class="mt-3"></div>
        </div>
        <div class="modal-footer"><button class="btn btn-contorno" data-bs-dismiss="modal" data-i18n="btn_cerrar"></button>
          <button class="btn btn-rosa" id="btnConfirmar" data-i18n="btn_confirmar"></button></div>
      </div></div></div>`);
    $('#btnConfirmar').on('click', confirmarPedido);
    $('#lineasCarrito').on('click', '[data-quitar]', function () {
      guardarCarrito(leerCarrito().filter(l => l.id !== $(this).data('quitar')));
      pintarCarrito();
    });
  }
  aplicarTextos('#modalCarrito');
  $('#msgCarrito').empty();
  pintarCarrito();
  bootstrap.Modal.getOrCreateInstance('#modalCarrito').show();
}

function pintarCarrito() {
  const c = leerCarrito();
  let total = 0;
  if (!c.length) { $('#lineasCarrito').html(`<p class="text-muted">${esc(t('carrito_vacio'))}</p>`); }
  else {
    $('#lineasCarrito').html(c.map(l => {
      total += l.cantidad * l.precio;
      return `<div class="d-flex justify-content-between align-items-center border-bottom py-2">
        <div><div class="fw-semibold">${esc(l.nombre)}</div>
        <small>${l.cantidad} × ${formatoPrecio(l.precio)}</small></div>
        <div class="text-end"><div>${formatoPrecio(l.cantidad * l.precio)}</div>
        <button class="btn btn-link btn-sm p-0" data-quitar="${l.id}">${esc(t('btn_quitar'))}</button></div></div>`;
    }).join(''));
  }
  $('#totalCarrito').text(formatoPrecio(total));
}

function confirmarPedido() {
  const c = leerCarrito();
  const $m = $('#msgCarrito');
  if (!c.length) { $m.html(`<div class="alert alert-warning">${esc(t('carrito_vacio'))}</div>`); return; }
  if (!DR.usuario) { $m.html(`<div class="alert alert-warning">${esc(t('pedido_login'))} <a href="login.html">${esc(t('nav_login'))}</a></div>`); return; }
  if (DR.usuario.rol !== 'cliente') { $m.html(`<div class="alert alert-warning">${esc(t('pedido_admin'))}</div>`); return; }
  $.ajax({
    url: 'Controllers/pedido.php', method: 'POST', contentType: 'application/json',
    data: JSON.stringify({ items: c.map(l => ({ id: l.id, cantidad: l.cantidad })), notas: $('#notasPedido').val() }),
    dataType: 'json'
  }).done(function (r) {
    guardarCarrito([]); pintarCarrito(); $('#notasPedido').val('');
    $m.html(`<div class="alert alert-success">${esc(t('pedido_ok'))} #${r.idPedido} — ${formatoPrecio(r.total)}</div>`);
  }).fail(function (x) {
    const k = (x.responseJSON && x.responseJSON.error) || 'err_generico';
    $m.html(`<div class="alert alert-danger">${esc(t(k))}</div>`);
  });
}

// ---------- arranque ---------- 
// Cada pagina llama a iniciarPagina(funcion) cuando ya hay sesion e idioma cargados
function iniciarPagina(alListo, rolRequerido) {
  $.when($.getJSON('Controllers/sesion.php'), cargarTextos()).done(function (s) {
    DR.usuario = s[0].usuario;
    armarMenu(); armarPie();
    if (rolRequerido && (!DR.usuario || DR.usuario.rol !== rolRequerido)) {
      aplicarTextos();
      $('#contenido').html(`<div class="container py-5"><div class="alert alert-warning">${esc(t('err_permiso'))}
        ${DR.usuario ? '' : `<a href="login.html">${esc(t('nav_login'))}</a>`}</div></div>`);
      return;
    }
    if (alListo) alListo();
    aplicarTextos();
  });
}

function tarjetaProducto(p, conBoton) {
  return `<div class="col-12 col-sm-6 col-lg-4"><div class="card tarjeta-prod">
    <img src="${esc(p.imagen)}" class="card-img-top" alt="${esc(p.nombre)}">
    <div class="card-body d-flex flex-column">
      <h5 class="card-title">${esc(p.nombre)}</h5>
      <p class="card-text flex-grow-1">${esc(p.descripcion)}</p>
      <div class="d-flex justify-content-between align-items-center">
        <span class="precio">${formatoPrecio(p.precio)}</span>
        ${conBoton ? `<button class="btn btn-rosa btn-sm" data-agregar="${p.id}">${esc(t('btn_agregar'))}</button>` : ''}
      </div></div></div></div>`;
}
function enlazarAgregar(lista) {
  $(document).off('click.agregar').on('click.agregar', '[data-agregar]', function () {
    if (DR.usuario && DR.usuario.rol !== 'cliente') { alert(t('pedido_admin')); return; }
    const p = lista.find(x => x.id === $(this).data('agregar'));
    agregarAlCarrito(p);
    const $b = $(this).text('✓');
    setTimeout(() => $b.text(t('btn_agregar')), 700);
  });
}
