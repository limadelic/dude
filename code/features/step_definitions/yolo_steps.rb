SSH_VARS = %w[SSH_CONNECTION KEYCHAIN_UNLOCKED].freeze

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
