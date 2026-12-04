# encoding: utf-8
# Resume en una línea por elemento la salida de read-design (design_content) guardada en un archivo:
# id, tipo, posición, tamaño, rotación, relleno o mediaId, borde, formato de texto y texto.
# Uso: LANG=en_US.UTF-8 ruby resumen_pagina.rb <archivo.txt>
require 'json'
raw = File.read(ARGV[0])
j = JSON.parse(raw) rescue (JSON.parse(JSON.parse(raw)[0]["text"]) rescue nil)
j ||= JSON.parse(raw[raw.index('{')..raw.rindex('}')])
puts "transaction: #{j['transaction_id'] || j.dig('transaction','id') || raw[/"transaction_id":"(\d+)"/,1]}"
pages = j.dig('design_content','pages') || j.dig('document','pages') || [j.dig('document','page')].compact
pages = [j['design_content']['page']] if pages.empty? && j['design_content']
(pages||[]).each do |pg|
  puts "PAGE #{pg['id']} #{pg['title']}"
  pg['elements'].each do |e|
    t = (e['textRegions']||[]).map{|r| r['characters']}.join('').gsub("\n"," / ")
    f = (e['textRegions']||[]).first&.dig('formatting')
    fill = e.dig('fill','media','mediaId') || e.dig('fill','color','color') || (e['paths']&.first&.dig('fill','color','color'))
    stroke = e['paths']&.first&.dig('stroke') || e['stroke']
    st = stroke && stroke['weight'].to_f>0 ? " stroke #{stroke['weight']} #{stroke.dig('color','color')}" : ""
    fm = f ? " [#{f['fontSize']} #{f['fontWeight']} #{f['color']} #{f['fontRef']}]" : ""
    puts "#{e['id']} #{e['type']} t#{e['top'].round} l#{e['left'].round} #{e['width'].round}x#{e['height'].round} r#{e['rotation']} op#{e['opacity']} #{fill}#{st}#{fm} #{t[0,140]}"
  end
end
