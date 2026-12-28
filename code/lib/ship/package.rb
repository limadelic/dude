require_relative '../dude/files'

class Ship
  class Package
    Files = Dude::Files
    VERSION = /(s\.version\s+= ')([^']+)'/

    def initialize(commit, shell)
      @commit = commit
      @shell = shell
    end

    def build(folder, number)
      export(folder)
      version = stamp("#{folder}/code/duder.gemspec", number)
      @shell.run(
        'gem build', 'gem', 'build', 'duder.gemspec', chdir: "#{folder}/code"
      )
      ["#{folder}/code/duder-#{version}.gem", version]
    end

    private

    def export(folder)
      tar = archive(folder)
      @shell.run('tar', 'tar', '-x', '-C', folder, '-f', tar)
    end

    def archive(folder)
      tar = File.join(folder, 'dude.tar')
      @shell.run(
        'git archive', 'git', '-C', repo_top, 'archive', '-o', tar, @commit,
        'code'
      )
      tar
    end

    def repo_top
      @shell.run('git rev-parse', 'git', 'rev-parse', '--show-toplevel').strip
    end

    def stamp(path, number)
      text = Files.read(path)
      version = "#{text[VERSION, 2]}.#{number}"
      Files.write(path, meta(text, version))
      version
    end

    def meta(text, version)
      stamped = text.sub(VERSION) { "#{$1}#{version}'" }
      stamped.sub(/^end\s*\z/, "  s.metadata['commit'] = '#{@commit}'\nend\n")
    end
  end
end
