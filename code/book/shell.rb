module Book
  class Shell
    KEYS = {
      home: '~', split: 'split', ls: 'ls', prev: 'prev', next: 'next',
      grep: 'grep', classic: 'exit'
    }.freeze

    def initialize(name, edition, banner, dude: nil, avatar: nil)
      @name = name
      @edition = edition
      @banner = banner
      @dude = dude
      @avatar = avatar
    end

    def html
      <<~HTML
        <section id="shell" aria-label="Shell">
        <div id="panes"><nav id="tree" aria-label="Files" hidden></nav>
        <div id="screen">
        <template id="motd"><div class="motd">#{picture('dude', @dude, 'The Dude in the shell')}<div class="facts">
        <p class="user">dude@shell</p>
        <pre class="banner" aria-hidden="true">#{@banner}</pre>
        <p class="name">#{@name.title}</p>
        <p>#{@name.subtitle}</p>
        <dl>#{facts}</dl>
        <div class="author">#{picture('avatar', @avatar, 'the human')}<p>#{@name.by}</p></div>
        </div></div></template>
        <div id="log" role="log"></div>
        <form id="prompt" autocomplete="off"><label for="command"></label><input id="command" type="text" autocapitalize="none" autocorrect="off" spellcheck="false" enterkeyhint="go" aria-label="Command"></form>
        </div><div id="ghost" aria-hidden="true" hidden></div></div>
        <nav id="status" aria-label="Shell keys"><b>[dude]</b><span id="at"></span>#{keys}</nav>
        </section>
      HTML
    end

    private

    def facts
      facts = { edition: @edition, patterns: '', agents: '', terms: '' }
      facts.merge(shell: 'dude').map do |key, value|
        %(<dt>#{key}</dt><dd data-fact="#{key}">#{value}</dd>)
      end.join
    end

    def picture(kind, source, label)
      return '' unless source

      %(<span class="#{kind}"><img src="#{source}" alt="#{label}"></span>)
    end

    def keys
      KEYS.map do |run, label|
        %(<button type="button" data-run="#{run}">#{label}</button>)
      end.join
    end
  end
end
