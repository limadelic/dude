require 'tmpdir'

module PomoOnHelpers
  def pomo_dir = @pomo_dir ||= build_pomo_dir

  def pomo_lock = File.join(pomo_dir, 'pomo.lock')

  def lock_pid = File.read(pomo_lock).to_i

  def stop_pomo_processes
    pids = [@stand_in_pid, (lock_pid if File.exist?(pomo_lock))].compact
    pids.uniq.each { |pid| stop(pid) }
  end

  def remove_pomo_dir
    Dir.glob(File.join(@pomo_dir, '**', '*')).sort.reverse_each do |entry|
      File.directory?(entry) ? Dir.rmdir(entry) : File.unlink(entry)
    end
    Dir.rmdir(@pomo_dir)
  end

  private

  def stop(pid)
    Process.kill('TERM', -pid)
  rescue Errno::ESRCH
    nil
  end

  def build_pomo_dir
    dir = Dir.mktmpdir('pomo_on')
    Dir.mkdir(File.join(dir, 'home'))
    make_false_stubs(File.join(dir, 'bin'))
    dir
  end

  def make_false_stubs(bin)
    Dir.mkdir(bin)
    %w[claude azor].each { |name| write_false(File.join(bin, name)) }
  end

  def write_false(path)
    File.write(path, "#!/bin/sh\nexit 1\n")
    File.chmod(0o755, path)
  end
end
