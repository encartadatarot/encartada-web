# encoding: utf-8
# Efemérides para "La purga": carta natal, posiciones en una fecha y tránsitos del año.
# Solo los siete planetas visibles. Zodiaco tropical, casas de signo entero.
# Método: elementos orbitales de Paul Schlyter (precisión ~1-2′ en planetas, ~2-5′ en la Luna),
# suficiente para grados y fechas de tránsitos; las horas exactas pueden moverse unos minutos.
#
# Uso (siempre con LANG=en_US.UTF-8):
#   ruby efemerides.rb natal --fecha 1990-01-15 --hora 08:30 --tz America/Bogota \
#        --lat 4.71 --lon -74.07 --nombre "Ana M." > natal.json
#   ruby efemerides.rb posiciones --utc 2026-12-04T15:00 [--natal natal.json]
#   ruby efemerides.rb tránsitos --natal natal.json --anio 2027 [--json]
#   ruby efemerides.rb rueda --natal natal.json --utc 2026-12-04T15:00 [--planetas Júpiter,Saturno,Sol] [--rayitas]
require 'json'
require 'time'

module Efem
  R = Math::PI / 180.0
  SIGNOS = %w[Aries Tauro Géminis Cáncer Leo Virgo Libra Escorpio Sagitario Capricornio Acuario Piscis]
  GLIFOS = %w[♈ ♉ ♊ ♋ ♌ ♍ ♎ ♏ ♐ ♑ ♒ ♓]
  PLANETAS = %w[Sol Luna Mercurio Venus Marte Júpiter Saturno]
  GLIFO_P = { 'Sol' => '☉', 'Luna' => '☽', 'Mercurio' => '☿', 'Venus' => '♀', 'Marte' => '♂',
              'Júpiter' => '♃', 'Saturno' => '♄', 'Fortuna' => '⊗', 'Espíritu' => '⊕', 'ASC' => 'ASC', 'MC' => 'MC' }
  # Regentes tradicionales por signo
  REGENTE = %w[Marte Venus Mercurio Luna Sol Mercurio Venus Marte Júpiter Saturno Saturno Júpiter]
  ROMANOS = %w[I II III IV V VI VII VIII IX X XI XII]
  MESES = %w[ene feb mar abr may jun jul ago sep oct nov dic]

  module_function

  def norm(x) x % 360.0 end
  def wrap(x) y = norm(x); y > 180 ? y - 360 : y end
  def sind(x) Math.sin(x * R) end
  def cosd(x) Math.cos(x * R) end
  def atan2d(y, x) norm(Math.atan2(y, x) / R) end

  def jd(t) t.to_f / 86400.0 + 2440587.5 end
  def dday(t) jd(t) - 2451543.5 end

  def elementos(nombre, d)
    case nombre
    when 'Sol'      then [0.0, 0.0, 282.9404 + 4.70935e-5 * d, 1.0, 0.016709 - 1.151e-9 * d, 356.0470 + 0.9856002585 * d]
    when 'Luna'     then [125.1228 - 0.0529538083 * d, 5.1454, 318.0634 + 0.1643573223 * d, 60.2666, 0.054900, 115.3654 + 13.0649929509 * d]
    when 'Mercurio' then [48.3313 + 3.24587e-5 * d, 7.0047 + 5.00e-8 * d, 29.1241 + 1.01444e-5 * d, 0.387098, 0.205635 + 5.59e-10 * d, 168.6562 + 4.0923344368 * d]
    when 'Venus'    then [76.6799 + 2.46590e-5 * d, 3.3946 + 2.75e-8 * d, 54.8910 + 1.38374e-5 * d, 0.723330, 0.006773 - 1.302e-9 * d, 48.0052 + 1.6021302244 * d]
    when 'Marte'    then [49.5574 + 2.11081e-5 * d, 1.8497 - 1.78e-8 * d, 286.5016 + 2.92961e-5 * d, 1.523688, 0.093405 + 2.516e-9 * d, 18.6021 + 0.5240207766 * d]
    when 'Júpiter'  then [100.4542 + 2.76854e-5 * d, 1.3030 - 1.557e-7 * d, 273.8777 + 1.64505e-5 * d, 5.20256, 0.048498 + 4.469e-9 * d, 19.8950 + 0.0830853001 * d]
    when 'Saturno'  then [113.6634 + 2.38980e-5 * d, 2.4886 - 1.081e-7 * d, 339.3939 + 2.97661e-5 * d, 9.55475, 0.055546 - 9.499e-9 * d, 316.9670 + 0.0334442282 * d]
    end
  end

  def orbita(n, i, w, a, e, m)
    m = norm(m)
    ea = m + (e / R) * sind(m) * (1 + e * cosd(m))
    8.times { ea = ea - (ea - (e / R) * sind(ea) - m) / (1 - e * cosd(ea)) }
    xv = a * (cosd(ea) - e)
    yv = a * Math.sqrt(1 - e * e) * sind(ea)
    v = atan2d(yv, xv)
    r = Math.sqrt(xv * xv + yv * yv)
    xh = r * (cosd(n) * cosd(v + w) - sind(n) * sind(v + w) * cosd(i))
    yh = r * (sind(n) * cosd(v + w) + cosd(n) * sind(v + w) * cosd(i))
    zh = r * (sind(v + w) * sind(i))
    [xh, yh, zh]
  end

  # Longitud y latitud eclípticas geocéntricas (grados, equinoccio de la fecha)
  def posicion(nombre, d)
    sn, si, sw, sa, se, sm = elementos('Sol', d)
    xs, ys, = orbita(sn, si, sw, sa, se, sm)
    return [atan2d(ys, xs), 0.0] if nombre == 'Sol'
    n, i, w, a, e, m = elementos(nombre, d)
    x, y, z = orbita(n, i, w, a, e, m)
    lon = atan2d(y, x)
    lat = atan2d(z, Math.sqrt(x * x + y * y))
    lat -= 360 if lat > 180
    if nombre == 'Luna'
      ms = sm; mm = m
      ls = norm(ms + sw); lm = norm(mm + w + n)
      dd = lm - ls; f = lm - n
      lon += -1.274 * sind(mm - 2 * dd) + 0.658 * sind(2 * dd) - 0.186 * sind(ms) -
             0.059 * sind(2 * mm - 2 * dd) - 0.057 * sind(mm - 2 * dd + ms) + 0.053 * sind(mm + 2 * dd) +
             0.046 * sind(2 * dd - ms) + 0.041 * sind(mm - ms) - 0.035 * sind(dd) - 0.031 * sind(mm + ms) -
             0.015 * sind(2 * f - 2 * dd) + 0.011 * sind(mm - 4 * dd)
      lat += -0.173 * sind(f - 2 * dd) - 0.055 * sind(mm - f - 2 * dd) - 0.046 * sind(mm + f - 2 * dd) +
             0.033 * sind(f + 2 * dd) + 0.017 * sind(2 * mm + f)
      return [norm(lon), lat]
    end
    if %w[Júpiter Saturno].include?(nombre)
      mj = norm(19.8950 + 0.0830853001 * d); msa = norm(316.9670 + 0.0334442282 * d)
      r = Math.sqrt(x * x + y * y + z * z)
      if nombre == 'Júpiter'
        lon += -0.332 * sind(2 * mj - 5 * msa - 67.6) - 0.056 * sind(2 * mj - 2 * msa + 21) +
               0.042 * sind(3 * mj - 5 * msa + 21) - 0.036 * sind(mj - 2 * msa) + 0.022 * cosd(mj - msa) +
               0.023 * sind(2 * mj - 3 * msa + 52) - 0.016 * sind(mj - 5 * msa - 69)
      else
        lon += 0.812 * sind(2 * mj - 5 * msa - 67.6) - 0.229 * cosd(2 * mj - 4 * msa - 2) +
               0.119 * sind(mj - 2 * msa - 3) + 0.046 * sind(2 * mj - 6 * msa - 69) + 0.014 * sind(mj - 3 * msa + 32)
        lat += -0.020 * cosd(2 * mj - 4 * msa - 2) + 0.018 * sind(2 * mj - 6 * msa - 49)
      end
      x = r * cosd(lat) * cosd(lon); y = r * cosd(lat) * sind(lon); z = r * sind(lat)
    end
    xg = x + xs; yg = y + ys; zg = z
    [atan2d(yg, xg), Math.atan2(zg, Math.sqrt(xg * xg + yg * yg)) / R]
  end

  def lon(nombre, d) posicion(nombre, d)[0] end
  def velocidad(nombre, d) wrap(lon(nombre, d + 0.25) - lon(nombre, d - 0.25)) * 2 end
  def nodo_medio(d) norm(125.1228 - 0.0529538083 * d) end

  def ejes(t, lat, lon_e)
    j = jd(t); tt = (j - 2451545.0) / 36525.0
    gmst = norm(280.46061837 + 360.98564736629 * (j - 2451545.0) + 0.000387933 * tt * tt)
    ramc = norm(gmst + lon_e)
    eps = 23.4393 - 3.563e-7 * (j - 2451543.5)
    mc = atan2d(sind(ramc), cosd(ramc) * cosd(eps))
    asc = atan2d(cosd(ramc), -(sind(ramc) * cosd(eps) + Math.tan(lat * R) * sind(eps)))
    [asc, mc]
  end

  def signo(l) (norm(l) / 30).floor end
  def gms(l)
    l = norm(l); s = signo(l); g = l - s * 30
    gi = g.floor; mi = ((g - gi) * 60).floor
    format('%d°%02d′ %s', gi, mi, SIGNOS[s])
  end
  def casa(l, asc) ((signo(l) - signo(asc)) % 12) + 1 end
  def fecha(t, hora = true)
    u = t.getutc
    hora ? format('%d %s %d %02d:%02d UTC', u.day, MESES[u.month - 1], u.year, u.hour, u.min) : format('%d %s', u.day, MESES[u.month - 1])
  end

  def parse_utc(s)
    s = s.strip
    s += ':00' if s =~ /T\d\d:\d\d\z/
    s += 'T12:00:00' if s =~ /\A\d{4}-\d\d-\d\d\z/
    Time.parse(s + (s =~ /Z|[+-]\d\d:?\d\d\z/ ? '' : 'Z')).utc
  end

  # ---------- carta natal ----------
  def natal(o)
    y, m, dd = o['fecha'].split('-').map(&:to_i)
    hh, mi = o['hora'].split(':').map(&:to_i)
    old = ENV['TZ']; ENV['TZ'] = o['tz']
    t = Time.local(y, m, dd, hh, mi, 0).getutc
    ENV['TZ'] = old
    lat = o['lat'].to_f; lon_e = o['lon'].to_f
    d = dday(t)
    asc, mc = ejes(t, lat, lon_e)
    pos = {}
    PLANETAS.each { |p| pos[p] = { 'lon' => lon(p, d).round(4), 'rx' => velocidad(p, d) < 0 } }
    sol = pos['Sol']['lon']; luna = pos['Luna']['lon']
    diurna = norm(sol - asc) > 180
    fortuna = diurna ? norm(asc + luna - sol) : norm(asc + sol - luna)
    espiritu = diurna ? norm(asc + sol - luna) : norm(asc + luna - sol)
    puntos = pos.merge('ASC' => { 'lon' => asc.round(4) }, 'MC' => { 'lon' => mc.round(4) },
                       'Fortuna' => { 'lon' => fortuna.round(4) }, 'Espíritu' => { 'lon' => espiritu.round(4) })
    puntos.each_value { |v| v['texto'] = gms(v['lon']); v['casa'] = casa(v['lon'], asc) }
    casas = (0..11).map { |k| s = (signo(asc) + k) % 12; { 'casa' => ROMANOS[k], 'signo' => SIGNOS[s], 'regente' => REGENTE[s] } }
    { 'nombre' => o['nombre'], 'nacimiento_local' => "#{o['fecha']} #{o['hora']} #{o['tz']}",
      'nacimiento_utc' => t.iso8601, 'lat' => lat, 'lon' => lon_e, 'secta' => diurna ? 'diurna' : 'nocturna',
      'puntos' => puntos, 'casas' => casas }
  end

  def profeccion(n, desde, hasta)
    nac = Time.parse(n['nacimiento_utc']).utc
    asc = n['puntos']['ASC']['lon']
    out = []
    (desde.year - 1..hasta.year).each do |yr|
      cumple = Time.utc(yr, nac.month, nac.day, nac.hour, nac.min)
      edad = yr - nac.year
      s = (signo(asc) + edad) % 12
      out << { 'desde' => cumple, 'edad' => edad, 'casa' => ROMANOS[edad % 12], 'signo' => SIGNOS[s], 'señor' => REGENTE[s] }
    end
    out.select { |p| p['desde'] <= hasta }.last(2).map do |p|
      p.merge('desde_txt' => fecha(p['desde'], false) + " #{p['desde'].year}")
    end
  end

  # ---------- búsqueda de eventos ----------
  def raiz(f, a, b)
    fa = f.call(a)
    40.times do
      mid = (a + b) / 2.0; fm = f.call(mid)
      if (fa < 0) == (fm < 0) then a = mid; fa = fm else b = mid end
    end
    (a + b) / 2.0
  end

  def cruces(f, d0, d1, paso)
    res = []; a = d0; fa = f.call(a)
    while a < d1
      b = a + paso; fb = f.call(b)
      res << raiz(f, a, b) if (fa < 0) != (fb < 0) && (fa - fb).abs < 90
      a = b; fa = fb
    end
    res
  end

  def tiempo(d) Time.at((d + 2451543.5 - 2440587.5) * 86400.0).utc end

  def eventos(n, anio)
    t0 = Time.utc(anio, 1, 1); t1 = Time.utc(anio + 1, 1, 1)
    d0 = dday(t0); d1 = dday(t1)
    asc = n ? n['puntos']['ASC']['lon'] : nil
    ev = []
    add = lambda do |d, tipo, texto, extra = {}|
      ev << { 'd' => d, 'fecha' => fecha(tiempo(d)), 'tipo' => tipo, 'texto' => texto }.merge(extra)
    end
    casa_txt = ->(l) { asc ? " (casa #{ROMANOS[casa(l, asc) - 1]})" : '' }

    # Ingresos y estaciones
    %w[Sol Mercurio Venus Marte Júpiter Saturno].each do |p|
      (0..11).each do |k|
        cruces(->(d) { wrap(lon(p, d) - k * 30) }, d0, d1, 0.5).each do |d|
          tipo = p == 'Sol' && k % 3 == 0 ? 'estación del año' : 'ingreso'
          # Si va retrógrado, cruza la frontera hacia atrás: entra en el signo anterior
          s = velocidad(p, d) < 0 ? (k - 1) % 12 : k
          txt = "#{p} entra en #{SIGNOS[s]}#{casa_txt.call(s * 30 + 1)}"
          txt += ' (Rx)' if velocidad(p, d) < 0
          txt = { 0 => 'Equinoccio de marzo', 3 => 'Solsticio de junio', 6 => 'Equinoccio de septiembre', 9 => 'Solsticio de diciembre' }[k] + " · #{txt}" if tipo == 'estación del año'
          add.call(d, tipo, txt, 'planeta' => p)
        end
      end
      next if p == 'Sol'
      cruces(->(d) { velocidad(p, d) }, d0, d1, 1.0).each do |d|
        l = lon(p, d); rx = velocidad(p, d + 1) < 0
        add.call(d, 'estación', "#{p} #{rx ? 'Rx' : 'directo'} en #{gms(l)}#{casa_txt.call(l)}", 'planeta' => p, 'lon' => l)
      end
    end

    # Lunaciones y posibles eclipses
    [[0, 'Luna nueva'], [180, 'Luna llena']].each do |ang, nom|
      cruces(->(d) { wrap(lon('Luna', d) - lon('Sol', d) - ang) }, d0, d1, 0.25).each do |d|
        l = lon('Luna', d); beta = posicion('Luna', d)[1].abs
        eclipse = ang == 0 ? (beta < 1.58) : (beta < 1.6)
        clase = if !eclipse then nil
                elsif ang == 0 then beta < 0.9 ? 'eclipse solar central (total/anular)' : 'eclipse solar parcial'
                else beta < 0.45 ? 'eclipse lunar total' : (beta < 1.0 ? 'eclipse lunar parcial' : 'eclipse lunar penumbral')
                end
        txt = "#{nom} en #{gms(l)}#{casa_txt.call(l)}"
        txt = "#{clase.capitalize} · #{txt} (confirmar tipo y hora en NASA/EclipseWise)" if clase
        add.call(d, clase ? 'eclipse' : 'lunación', txt, 'lon' => l)
      end
    end

    # Aspectos entre planetas en tránsito (mundanos)
    pares = [%w[Júpiter Saturno], %w[Marte Júpiter], %w[Marte Saturno], %w[Sol Júpiter], %w[Sol Saturno],
             %w[Sol Marte], %w[Venus Marte], %w[Venus Júpiter], %w[Venus Saturno]]
    asp = { 0 => 'conjunción', 180 => 'oposición', 90 => 'cuadratura', 270 => 'cuadratura', 120 => 'trígono', 240 => 'trígono' }
    pares.each do |a, b|
      asp.each do |ang, nom|
        next if a == 'Sol' && b == 'Marte' && ![0, 180].include?(ang)
        next if a == 'Venus' && ![0, 180].include?(ang)
        cruces(->(d) { wrap(lon(a, d) - lon(b, d) - ang) }, d0, d1, 0.5).each do |d|
          add.call(d, 'aspecto mundano', "#{a} #{nom} #{b} (#{gms(lon(a, d))} / #{gms(lon(b, d))})")
        end
      end
    end

    return ev.sort_by { |e| e['d'] } unless n

    # Tránsitos a la carta natal
    natales = n['puntos']
    trans = {
      'Saturno' => [0, 180, 90, 270, 120, 240], 'Júpiter' => [0, 180, 90, 270, 120, 240],
      'Marte' => [0, 180, 90, 270], 'Sol' => [0], 'Venus' => [0], 'Mercurio' => []
    }
    trans.each do |p, angs|
      natales.each do |np, v|
        objetivo = v['lon']
        lista = angs.dup
        # Sol y Venus: solo retornos y paso por ejes/luminarias
        if %w[Sol Venus].include?(p)
          next unless np == p || %w[ASC MC Sol Luna].include?(np)
        end
        lista.each do |ang|
          cruces(->(d) { wrap(lon(p, d) - objetivo - ang) }, d0, d1, 0.5).each do |d|
            nom = asp[ang]
            txt = if np == p && ang == 0 then "RETORNO DE #{p.upcase} (#{gms(objetivo)})"
                  else "#{p} #{nom} #{np} natal (#{gms(objetivo)})"
                  end
            txt += ' Rx' if velocidad(p, d) < 0
            add.call(d, np == p && ang == 0 ? 'retorno' : 'tránsito natal', txt, 'planeta' => p, 'natal' => np, 'aspecto' => nom)
          end
        end
      end
    end
    # Estaciones y lunaciones/eclipses que caen a menos de 3° de un punto natal
    ev.each do |e|
      next unless e['lon'] && %w[estación eclipse lunación].include?(e['tipo'])
      cerca = natales.select { |_, v| wrap(e['lon'] - v['lon']).abs <= 3 }.keys
      opuestos = natales.select { |_, v| (wrap(e['lon'] - v['lon']).abs - 180).abs <= 3 }.keys
      e['sobre_natal'] = cerca unless cerca.empty?
      e['opuesto_natal'] = opuestos unless opuestos.empty?
      e['texto'] += " → sobre #{cerca.join(', ')} natal" unless cerca.empty?
      e['texto'] += " → opuesto a #{opuestos.join(', ')} natal" unless opuestos.empty?
    end
    ev.reject! { |e| e['tipo'] == 'lunación' && !e['sobre_natal'] && !e['opuesto_natal'] }
    ev.sort_by { |e| e['d'] }
  end

  # Geometría de la rueda de la diapositiva "Tu purga" (ver references/canva-plantilla.md)
  def rueda(n, t, transitantes = %w[Júpiter Saturno Sol], con_rayitas = false)
    asc = n['puntos']['ASC']['lon']; mc = n['puntos']['MC']['lon']
    cx = 540.0; cy = 790.0
    ang = ->(l) { 180 + wrap(l - asc) } # ASC a la izquierda, sentido antihorario
    xy = ->(l, r) { a = ang.call(l); [cx + r * cosd(a), cy - r * sind(a)] }
    out = { 'centro' => [cx, cy], 'asc' => asc, 'mc' => mc }
    out['signos'] = (0..11).map do |k|
      x, y = xy.call(k * 30 + 15, 272.5)
      { 'signo' => SIGNOS[k], 'glifo' => GLIFOS[k] + "\uFE0E", 'left' => (x - 20).round(1), 'top' => (y - 14).round(1) }
    end
    out['cuspides_rotacion'] = (0..5).map { |k| (-(ang.call(k * 30)) % 180).round(2) }
    out['eje_mc_rotacion'] = (-(ang.call(mc)) % 180).round(2)
    out['numerales'] = (0..11).map do |k|
      x, y = xy.call((signo(asc) + k) * 30 + 15, 100)
      { 'casa' => ROMANOS[k], 'left' => (x - 20).round(1), 'top' => (y - 8.4).round(1) }
    end
    out['natales'] = %w[Sol Luna Mercurio Venus Marte Júpiter Saturno Fortuna].map do |p|
      x, y = xy.call(n['puntos'][p]['lon'], 212)
      { 'punto' => p, 'glifo' => GLIFO_P[p] + "\uFE0E", 'lon' => n['puntos'][p]['texto'], 'left' => (x - 20).round(1), 'top' => (y - 14.4).round(1) }
    end
    d = dday(t)
    out['transitos'] = transitantes.map do |p|
      l = lon(p, d)
      xi, yi = xy.call(l, 300)
      xg, yg = xy.call(l, 322)
      xl, yl = xy.call(l, 372)
      g = l - signo(l) * 30
      { 'planeta' => p, 'lon' => gms(l), 'rx' => velocidad(p, d) < 0, 'casa' => ROMANOS[casa(l, asc) - 1],
        'punto' => [xi.round(1), yi.round(1)],
        'punto_left' => (xi - 6).round(2), 'punto_top' => (yi - 6).round(2),
        'glifo_left' => (xg - 20).round(1), 'glifo_top' => (yg - 16.8).round(1),
        'etiqueta' => format("%d°%02d′ %s%s", g.floor, ((g - g.floor) * 60).floor, GLIFOS[signo(l)] + "︎", velocidad(p, d) < 0 ? ' Rx' : ''),
        'etiqueta_left' => (xl - 60).round(1), 'etiqueta_top' => (yl - 10.4).round(1) }
    end
    # Líneas del triángulo: rectángulos de 8 px de alto (viewBox 3, banda 0.6–2.4) girados
    pts = out['transitos'].map { |tr| tr['punto'] }
    out['triangulo'] = pts.each_with_index.map do |(x1, y1), k|
      x2, y2 = pts[(k + 1) % pts.size]
      w = Math.sqrt((x2 - x1)**2 + (y2 - y1)**2)
      rot = Math.atan2(y2 - y1, x2 - x1) / R
      { 'de' => out['transitos'][k]['planeta'], 'a' => out['transitos'][(k + 1) % pts.size]['planeta'],
        'width' => w.round(2), 'height' => 8, 'left' => ((x1 + x2) / 2 - w / 2).round(2), 'top' => ((y1 + y2) / 2 - 4).round(2),
        'rotation' => rot.round(2), 'path' => "M0 0.6H#{w.round(2)}V2.4H0Z", 'view_box' => [w.round(2), 3] }
    end
    out['rayitas'] = rayitas(asc) if con_rayitas
    out
  end

  # Rayitas de grados (cada 1°) y decanos (cada 10°, más largas), como polígonos rellenos:
  # en Canva los trazos sin relleno no se ven. insert_shape top 490, left 240, 600x600, viewBox 600, color #ffffff.
  def rayitas(asc)
    c = 300.0; r = 299.5
    tick = lambda do |l, largo, medio|
      a = (180 + (l - asc)) * R
      ux = Math.cos(a); uy = -Math.sin(a); px = -uy; py = ux
      o = [c + r * ux, c + r * uy]; i = [c + (r - largo) * ux, c + (r - largo) * uy]
      q = [[o[0] + px * medio, o[1] + py * medio], [o[0] - px * medio, o[1] - py * medio],
           [i[0] - px * medio, i[1] - py * medio], [i[0] + px * medio, i[1] + py * medio]]
      'M' + q.map { |x, y| "#{x.round(2)} #{y.round(2)}" }.join('L') + 'Z'
    end
    grados = []; decanos = []
    (0...360).each { |g| g % 10 == 0 ? decanos << tick.call(g, 16, 1.0) : grados << tick.call(g, 8, 0.6) }
    { 'grados' => grados.join, 'decanos' => decanos.join }
  end
end

# ---------- CLI ----------
cmd = ARGV.shift
opts = {}
while (a = ARGV.shift)
  if a.start_with?('--')
    k = a.sub(/\A--/, '')
    opts[k] = (ARGV.first && !ARGV.first.start_with?('--')) ? ARGV.shift : true
  end
end
leer_natal = -> { opts['natal'] ? JSON.parse(File.read(opts['natal'])) : nil }

case cmd
when 'natal'
  %w[fecha hora tz lat lon].each { |k| abort("Falta --#{k}") unless opts[k] }
  puts JSON.pretty_generate(Efem.natal(opts))
when 'posiciones'
  t = Efem.parse_utc(opts['utc'] || Time.now.utc.iso8601)
  n = leer_natal.call; d = Efem.dday(t)
  puts "Posiciones #{Efem.fecha(t)}"
  Efem::PLANETAS.each do |p|
    l = Efem.lon(p, d)
    extra = n ? "  casa #{Efem::ROMANOS[Efem.casa(l, n['puntos']['ASC']['lon']) - 1]}" : ''
    puts format('  %-9s %-18s %s%s', p, Efem.gms(l), Efem.velocidad(p, d) < 0 ? 'Rx' : '  ', extra)
  end
when 'tránsitos', 'transitos'
  anio = (opts['anio'] || Time.now.year + 1).to_i
  n = leer_natal.call
  ev = Efem.eventos(n, anio)
  if opts['json']
    puts JSON.pretty_generate(ev.map { |e| e.reject { |k, _| k == 'd' } })
  else
    if n
      puts "Profección: " + Efem.profeccion(n, Time.utc(anio, 1, 1), Time.utc(anio, 12, 31)).map { |p|
        "desde #{p['desde_txt']} casa #{p['casa']} (#{p['signo']}), señor del año #{p['señor']}" }.join(' | ')
    end
    ev.each { |e| puts "#{e['fecha'].ljust(22)} [#{e['tipo']}] #{e['texto']}" }
  end
when 'rueda'
  n = leer_natal.call or abort('Falta --natal')
  t = Efem.parse_utc(opts['utc'] || Time.now.utc.iso8601)
  tr = opts['planetas'].is_a?(String) ? opts['planetas'].split(',') : %w[Júpiter Saturno Sol]
  puts JSON.pretty_generate(Efem.rueda(n, t, tr, opts['rayitas'] == true))
else
  puts File.read(__FILE__).lines.take_while { |l| l.start_with?('#') }.join
end
