require 'timeout'

module Gone
  def gone?(pid)
    Timeout.timeout(5) { sleep 0.05 until zombie_or_gone?(pid) }
    true
  rescue Timeout::Error
    false
  end

  def zombie_or_gone?(pid)
    stat = `ps -o stat= -p #{pid}`.strip
    stat.empty? || stat.start_with?('Z')
  end
end
