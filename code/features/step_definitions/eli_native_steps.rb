Given(/^the folder is a git repo on the branch "([^"]+)"$/) do |branch|
  git = ['git', '-C', @folder]
  env = { 'HOME' => @home }
  system(env, *git, 'init', '-q', '-b', 'main')
  identity = ['-c', 'user.name=dude', '-c', 'user.email=dude@example.com']
  system(env, *git, *identity, 'commit', '-q', '--allow-empty', '-m', 'start')
  system(env, *git, 'checkout', '-q', '-b', branch)
end
