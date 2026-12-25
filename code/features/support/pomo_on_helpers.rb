require 'open3'
require 'timeout'
require 'tmpdir'
require_relative '../../lib/cuke/paths'

module PomoOnHelpers
  def pomo_dir = @pomo_dir ||= build_pomo_dir

  def pomo_status = File.join(pomo_dir, 'pomo.status')

  def pomo_lock = File.join(pomo_dir, 'pomo.lock')

  def lock_pid = File.read(pomo_lock).to_i

  def write_lock(pid) = File.write(pomo_lock, "#{pid}\n")

  def run_pomo(line)
    Timeout.timeout(5) { capture_pomo(line.split.drop(1)) }
  rescue Timeout::Error
    raise 'still running after 5 seconds: a timer kept the output pipe'
  end

  def capture_pomo(args)
    @out, @err, @status = Open3.capture3(
      pomo_env, Cuke::Paths::DUDE_BIN, *args
    )
  end

  def start_stand_in
    script = File.join(pomo_dir, 'timer.sh')
    File.write(script, "sleep 600\n")
    @stand_in_pid = Process.spawn('sh', script, out: File::NULL, err: File::NULL)
    Process.detach(@stand_in_pid)
  end

  def ended_pid
    pid = Process.spawn('true')
    Process.wait(pid)
    pid
  end

  def stop_pomo_processes
    pids = [@stand_in_pid, (lock_pid if File.exist?(pomo_lock))].compact
    pids.uniq.each { |pid| stop(pid) }
  end

  def remove_pomo_dir
    return unless @pomo_dir

    Dir.glob(File.join(@pomo_dir, '**', '*')).sort.reverse_each do |entry|
      File.directory?(entry) ? Dir.rmdir(entry) : File.unlink(entry)
    end
    Dir.rmdir(@pomo_dir)
  end

  private

  def stop(pid)
    Process.kill('TERM', pid)
  rescue Errno::ESRCH
    nil
  end

  def pomo_env
    {
      'HOME' => File.join(pomo_dir, 'home'),
      'POMO_STATUS_FILE' => pomo_status,
      'PATH' => "#{File.join(pomo_dir, 'bin')}:#{ENV.fetch('PATH')}",
      'RUBYLIB' => Cuke::Paths::DUDE_LIB
    }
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
