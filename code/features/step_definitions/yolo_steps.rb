SSH_VARS = %w[SSH_CONNECTION KEYCHAIN_UNLOCKED]

Before do
  @saved_ssh_vars = ENV.to_h.slice(*SSH_VARS)
  SSH_VARS.each { |name| ENV.delete(name) }
end

After do
  SSH_VARS.each { |name| ENV.delete(name) }
  ENV.update(@saved_ssh_vars)
end

Given('the shell is over ssh') do
  ENV['SSH_CONNECTION'] = '10.0.0.1 22 10.0.0.2 22'
end

Given('the shell is not over ssh') do
  ENV.delete('SSH_CONNECTION')
end

Given('the keychain is unlocked') do
  ENV['KEYCHAIN_UNLOCKED'] = 'true'
end

Given('the keychain is not unlocked') do
  ENV.delete('KEYCHAIN_UNLOCKED')
end

Given('the claude exits 1') do
  write_bin('claude_fails', '')
end

Given('there is no claude') do
  raise 'no @home: refusing to write the real zshrc' unless @home

  File.delete(File.join(@bin, 'claude'))
  claude_in = ->(dir) { File.exist?(File.join(dir, 'claude')) }
  ruby_in = ->(dir) { File.executable?(File.join(dir, 'ruby')) }
  dirs = ENV.fetch('PATH').split(':').reject(&claude_in)
  folders = [@bin, File.join(DudeGrammar::ROOT, 'bin'), *dirs]
  raise "a claude is still in #{folders.join(':')}" if folders.any?(&claude_in)
  raise "no ruby in #{folders.join(':')}" unless folders.any?(&ruby_in)

  write_zshrc(folders)
end
