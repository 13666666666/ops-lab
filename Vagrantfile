Vagrant.configure("2") do |config|
  config.vm.box = "bento/ubuntu-22.04"
  config.vm.network "private_network", ip: "192.168.56.10"
  # 把虚拟机的 80 端口映射到宿主机 8080：浏览器访问 http://localhost:8080
  config.vm.network "forwarded_port", guest: 80, host: 8080, auto_correct: true
  config.vm.provider "vmware_desktop" do |v|
    v.memory = 2048
    v.cpus = 2
    v.gui = false
    # 额外数据盘：sata0:2（sata0:0 是系统盘，sata0:1 是光驱）
    v.vmx["sata0:2.present"] = "TRUE"
    v.vmx["sata0:2.filename"] = "E:/ops-lab/disk2.vmdk"
    v.vmx["sata0:2.mode"] = "persistent"
  end
end
