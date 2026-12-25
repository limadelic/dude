require 'fileutils'
require 'json'

module UninstallDudesSteps
  def stub_claude(text)
    path = File.join(@root, 'stubs', 'claude')
    File.write(path, "#!/bin/sh\ncat <<'JSON'\n#{text}\nJSON\n")
    File.chmod(0o755, path)
  end

  def ann_home = claude_file('dudes/ann')

  def dom_dir = File.join(sandbox_home, 'dom')

  def team_path = File.join(@root, 'team-code')

  def roster_path = claude_file('dude/roster.json')

  def write_roster(silos, doms = {})
    write_claude_file(
      'dude/roster.json',
      JSON.pretty_generate('silos' => silos, 'doms' => doms) + "\n"
    )
  end

  def printed_folder
    @out[/went to (\S+)/, 1] or raise "no folder in:\n#{@out}"
  end
end

World(UninstallDudesSteps)

Given('a dude named ann is made as dude new makes one') do
  write_claude_file('dudes/ann/CLAUDE.md', "You are ann.\n")
  write_claude_file('dudes/ann/CLAUDE.local.md', "# ann\n")
  write_roster(
    'ann' => { 'id' => 'sess-ann', 'type' => 'solo', 'home' => ann_home }
  )
end

Given('a dom named team is made as dude new makes one') do
  FileUtils.mkdir_p(dom_dir)
  File.symlink(team_path, File.join(dom_dir, 'team'))
  File.symlink('team', File.join(dom_dir, 'team  🐶'))
  silos = JSON.parse(File.read(roster_path)).fetch('silos')
  doms = { 'team' => { 'label' => '~/dom/team  🐶', 'path' => team_path } }
  silos.each_key do |name|
    write_claude_file(
      "dudes/#{name}/CLAUDE.md",
      "You are #{name}, a solo of team.\n"
    )
  end
  write_roster(silos.transform_values { _1.merge('dom' => 'team') }, doms)
end

Given('the dom team has a fork named fast') do
  File.symlink('team', File.join(dom_dir, 'team⑂fast'))
  roster = JSON.parse(File.read(roster_path))
  row = { 'label' => '~/dom/team⑂fast', 'path' => team_path }
  fork = { 'team⑂fast' => row.merge('parent' => 'team') }
  write_roster(roster['silos'], roster['doms'].merge(fork))
end

Then('the link of the fork fast is in the printed folder') do
  link = File.join(printed_folder, 'dom', 'team⑂fast')
  raise "no link #{link}" unless File.symlink?(link)
end

Then('the dom links of team are in the printed folder') do
  %w[team team\ \ 🐶].each do |name|
    link = File.join(printed_folder, 'dom', name)
    raise "no link #{link}" unless File.symlink?(link)
    raise "#{name} is still in dom" if File.symlink?(File.join(dom_dir, name))
  end
end

Then('the dom links of team are still in dom') do
  %w[team team\ \ 🐶].each do |name|
    raise "no #{name} in dom" unless File.symlink?(File.join(dom_dir, name))
  end
end

Then('the dom folder is gone') do
  raise 'dom folder is still there' if File.exist?(dom_dir)
end

Then('the dom link to ann is still there') do
  raise 'link is gone' unless File.symlink?(File.join(dom_dir, 'ann'))
end

Given('the user has notes in the dude home of ann') do
  write_claude_file('dudes/ann/notes.txt', "mine\n")
end

Given('a dom link points to the dude home of ann') do
  FileUtils.mkdir_p(dom_dir)
  File.symlink(ann_home, File.join(dom_dir, 'ann'))
end

Given('a dom link points to elsewhere') do
  FileUtils.mkdir_p(dom_dir)
  File.symlink(File.join(@root, 'elsewhere'), File.join(dom_dir, 'mine'))
end

Given('claude lists no agents') do
  stub_claude('[]')
end

Given('claude lists a running dude named ann') do
  stub_claude('[{"name":"ann","state":"running","id":"sess-ann"}]')
end

Given('the dude home of ann is a link to a folder elsewhere') do
  real = File.join(@root, 'elsewhere')
  FileUtils.mkdir_p(real)
  FileUtils.mkdir_p(claude_file('dudes'))
  File.symlink(real, ann_home)
  write_roster('ann' => { 'home' => ann_home })
end

Given('a silos home named ann with a roster row') do
  path = claude_file('silos/ann')
  FileUtils.mkdir_p(path)
  File.write(File.join(path, 'CLAUDE.md'), "You are ann.\n")
  write_roster('ann' => { 'home' => path })
end

Given('a user folder named mine is in the dudes folder') do
  write_claude_file('dudes/mine/notes.txt', "mine\n")
end

Then('the dude home of ann is in the printed folder') do
  home = File.join(printed_folder, 'dudes/ann/CLAUDE.md')
  raise "no #{home}" unless File.file?(home)
  raise 'the dude home is still in the sample home' if File.exist?(ann_home)
end

Then('the notes of ann are still in the sample home') do
  notes = File.join(ann_home, 'notes.txt')
  raise "no #{notes}" unless File.read(notes) == "mine\n"
end

Given('the local of ann is edited') do
  write_claude_file('dudes/ann/CLAUDE.local.md', "# ann\nmine\n")
end

Given('a dude named bob with notes is made') do
  write_claude_file('dudes/bob/CLAUDE.md', "You are bob.\n")
  write_claude_file('dudes/bob/CLAUDE.local.md', "# bob\n")
  write_claude_file('dudes/bob/notes.txt', "mine\n")
  silos = JSON.parse(File.read(roster_path)).fetch('silos')
  write_roster(
    silos.merge(
      'bob' => {
        'id' => 'sess-bob', 'type' => 'solo',
        'home' => claude_file('dudes/bob')
      }
    )
  )
end

Then('the dude home of bob is still in the sample home') do
  claude = claude_file('dudes/bob/CLAUDE.md')
  raise 'home of bob is gone' unless File.file?(claude)
end

Then('the sample roster has only the row of bob') do
  silos = JSON.parse(File.read(roster_path)).fetch('silos')
  raise "rows are #{silos.keys}" unless silos.keys == %w[bob]
end

Given('a dom link points to the dude home of bob') do
  FileUtils.mkdir_p(dom_dir)
  File.symlink(claude_file('dudes/bob'), File.join(dom_dir, 'bob'))
end

Given('the roster bytes are noted') do
  @roster_bytes = File.binread(roster_path)
end

Then('the roster bytes are the same as noted') do
  raise 'roster bytes changed' unless File.binread(roster_path) == @roster_bytes
end

Then('the sample roster is gone') do
  raise 'roster is still there' if File.exist?(roster_path)
end

Then('the sample roster is still there') do
  raise 'roster is gone' unless File.file?(roster_path)
end

Then('the dude home of ann is still in the sample home') do
  claude = File.join(ann_home, 'CLAUDE.md')
  raise 'home of ann is gone' unless File.file?(claude)
end

Then('the dom link to elsewhere is still there') do
  raise 'link is gone' unless File.symlink?(File.join(dom_dir, 'mine'))
end

Then('the silos home of ann is still there') do
  silos = claude_file('silos/ann/CLAUDE.md')
  raise 'silos home is gone' unless File.file?(silos)
end

Then('the user folder mine is still there') do
  notes = claude_file('dudes/mine/notes.txt')
  raise 'user folder is gone' unless File.file?(notes)
end

Then('the dudes link of ann is still there') do
  raise 'link is gone' unless File.symlink?(ann_home)
end

Given('claude fails to list agents') do
  path = File.join(@root, 'stubs', 'claude')
  File.write(path, "#!/bin/sh\necho '[]'\nexit 1\n")
  File.chmod(0o755, path)
end

Given('claude lists a session with a cwd in the dude home of ann') do
  cwd = File.join(ann_home, 'sub')
  rows = [{ 'name' => 'zed', 'state' => 'idle', 'cwd' => cwd }]
  stub_claude(JSON.generate(rows))
end

Given('a silos folder named old with no row') do
  FileUtils.mkdir_p(claude_file('silos/old'))
end

Given('a dude named ann and a running dude named bob are made') do
  write_claude_file('dudes/ann/CLAUDE.md', "You are ann.\n")
  write_claude_file('dudes/ann/CLAUDE.local.md', "# ann\n")
  write_claude_file('dudes/bob/CLAUDE.md', "You are bob.\n")
  write_claude_file('dudes/bob/CLAUDE.local.md', "# bob\n")
  write_roster(
    'ann' => { 'id' => 'sess-ann', 'type' => 'solo', 'home' => ann_home },
    'bob' => {
      'id' => 'sess-bob', 'type' => 'solo', 'home' => claude_file('dudes/bob')
    }
  )
  stub_claude('[{"name":"bob","state":"running","id":"sess-bob"}]')
end

Given('the silos folder cannot be read') do
  FileUtils.mkdir_p(claude_file('silos'))
  File.chmod(0o000, claude_file('silos'))
end

Given('the dom folder cannot be read') do
  File.chmod(0o000, dom_dir)
end

After('@uninstall') do
  File.chmod(0o755, dom_dir) if File.directory?(dom_dir)
end
