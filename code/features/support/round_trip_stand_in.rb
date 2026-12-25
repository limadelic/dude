module RoundTripStandIn
  SCRIPT = <<~'RUBY'
    require 'json'
    require 'fileutils'
    require 'securerandom'

    JOBS = File.join(ENV.fetch('HOME'), '.claude', 'jobs')

    def rows = Dir.glob(File.join(JOBS, '*', 'state.json')).map { JSON.parse(File.read(_1)) }

    def save(row)
      FileUtils.mkdir_p(File.join(JOBS, row['id']))
      File.write(File.join(JOBS, row['id'], 'state.json'), JSON.generate(row))
    end

    def row(job)
      shown = job.slice('id', 'name', 'state', 'status', 'sessionId', 'cwd')
      shown['pid'] = 4242 unless job['state'] == 'stopped'
      shown
    end

    def put(key, changes)
      row = rows.find { [_1['id'], _1['sessionId']].include?(key) } or abort "No job matching '#{key}'"
      save(row.merge(changes))
      row
    end

    if ARGV.include?('--dangerously-skip-permissions') && ARGV.first == 'agents'
      File.write(File.join(ENV.fetch('HOME'), 'views'), "#{ARGV.join(' ')}\n", mode: 'a')
      exit
    end

    case ARGV.first
    when 'agents'
      list = rows.reject { _1['removed'] }
      list = list.reject { _1['state'] == 'stopped' } unless ARGV.include?('--all')
      puts JSON.generate(list.map { row(_1) })
    when 'stop' then put(ARGV[1], 'state' => 'stopped')
    when 'rm' then put(ARGV[1], 'removed' => true, 'state' => 'stopped')
    when 'respawn'
      put(ARGV[1], 'state' => 'working')
      puts "respawned #{ARGV[1]}"
    else
      index = ARGV.index('--resume')
      if index
        row = put(ARGV[index + 1], 'state' => 'working', 'removed' => false)
      else
        id = SecureRandom.hex(4)
        row = { 'id' => id, 'name' => ARGV[ARGV.index('--name') + 1], 'sessionId' => "#{id}-0000-4000-8000-000000000000", 'state' => 'working', 'status' => 'idle', 'cwd' => Dir.pwd }
        save(row)
        dir = File.join(ENV.fetch('HOME'), '.claude', 'projects', Dir.pwd.tr('/.', '--'))
        FileUtils.mkdir_p(dir)
        FileUtils.touch(File.join(dir, "#{row['sessionId']}.jsonl"))
      end
      puts "backgrounded · #{row['id']}"
    end
  RUBY

  def self.script = "#!#{RbConfig.ruby}\n#{SCRIPT}"
end
