require 'open3'

module Zsh
  def self.capture(env, dir, command, input: '', flags: %w[-lic])
    Open3.capture3(env, 'zsh', *flags, command, chdir: dir, stdin_data: input)
  end

  def self.into_file(env, dir, command, file)
    pid = Process.spawn(
      env, 'zsh', '-lic', command,
      chdir: dir, in: '/dev/null', out: file, err: file, pgroup: true
    )
    Process.wait2(pid).last
  end
end
