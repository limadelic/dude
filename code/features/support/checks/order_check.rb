module OrderCheck
  def order_check(table)
    wanted = table.raw.flatten
    found = plain.lines.map(&:strip) & wanted
    raise "Expected order #{wanted}, got #{found}" unless found == wanted
  end
end
