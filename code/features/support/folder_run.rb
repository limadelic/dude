module FolderRun
  def enter_folder(name)
    raise 'no @roster tag: refusing to use the real home' unless @home

    @folder = File.join(@home, name)
    FileUtils.mkdir_p(@folder)
  end
end
