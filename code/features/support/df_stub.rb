module DfStub
  def df_stub
    <<~SH
      #!/bin/sh
      echo 'Filesystem 1024-blocks Used Available Capacity Mounted on'
      echo '/dev/fig 971350180 827195092 121424052 88% /fig'
    SH
  end
end
