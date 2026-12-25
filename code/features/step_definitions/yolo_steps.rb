SSH_VARS = %w[SSH_CONNECTION KEYCHAIN_UNLOCKED]

Before do
  @saved_ssh_vars = ENV.to_h.slice(*SSH_VARS)
  SSH_VARS.each { |name| ENV.delete(name) }
end

After do
  SSH_VARS.each { |name| ENV.delete(name) }
  ENV.update(@saved_ssh_vars)
end
