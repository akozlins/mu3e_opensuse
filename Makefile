#

.ONESHELL :
SHELL := /bin/bash
.SHELLFLAGS := -euf -c

init :
	# gcc15
	sudo zypper install --no-confirm gcc15-c++
	sudo update-alternatives --install /usr/bin/gcc gcc /usr/bin/gcc-15 150
	sudo update-alternatives --install /usr/bin/g++ g++ /usr/bin/g++-15 150
	sudo update-alternatives --install /usr/bin/cc cc /usr/bin/gcc 10
	sudo update-alternatives --install /usr/bin/c++ c++ /usr/bin/g++ 10
	# tools
	sudo zypper install --no-confirm \
	    cmake fzf git gitk htop make mc ninja patch ripgrep tmux zsh \
	# libs
	sudo zypper install --no-confirm \
	    'xorg-*-devel' 'libboost_*1_86_0-devel' 'libQt5*-devel'
	sudo zypper install --no-confirm \
	    eigen3-devel liblz4-devel libcurl-devel fmt-devel gtkmm3-devel
	sudo zypper install --no-confirm \
	    libnsl-stub1
	# - geant4
	sudo zypper install --no-confirm \
	    libexpat-devel libqt5-creator libXmu-devel
	# - root
	sudo zypper install --no-confirm \
	    libX11-devel libXpm-devel libXft-devel libXext-devel libopenssl-devel libpng16-devel libxml2-devel


GEANT4_TAG := v11.3.2

.PHONY : geant4-prepare
geant4/.git/config :
	git clone https://gitlab.cern.ch/geant4/geant4 --branch $(GEANT4_TAG)

.PHONY : geant4-make
geant4-make : geant4/.git/config
	mkdir -p geant4/cmake-build
	cd geant4/cmake-build
	cmake \
	    -DCMAKE_BUILD_TYPE=RelWithDebInfo \
	    -DCMAKE_INSTALL_PREFIX=/opt/geant4-$(GEANT4_TAG) \
	    -DCMAKE_CXX_STANDARD=20 \
	    -DLLVM_CXX_STD=c++20 \
	    -DGEANT4_INSTALL_DATA=ON \
	    -DGEANT4_USE_OPENGL_X11=OFF \
	    -DGEANT4_USE_QT=ON \
	    -G Ninja \
	    ..
	ninja

geant4-install :
	cd geant4/cmake-build
	sudo ninja install
	sudo ln -sf -T geant4-$(GEANT4_TAG) /opt/geant4

ROOT_TAG := v6-40-04

root/.git/config :
	git clone https://github.com/root-project/root --branch $(ROOT_TAG)

root-make : root/.git/config
	mkdir -p root/cmake-build
	cd root/cmake-build
	cmake \
	    -DCMAKE_BUILD_TYPE=RelWithDebInfo \
	    -DCMAKE_INSTALL_PREFIX=/opt/root-$(ROOT_TAG) \
	    -DCMAKE_CXX_STANDARD=20 \
	    -DLLVM_CXX_STD=c++20 \
	    -Ddavix=OFF -Dvdt=OFF -Dxrootd=OFF \
	    -Dbuiltin_gif=ON \
	    -G Ninja \
	    ..
	ninja

root-install :
	cd root/cmake-build
	sudo ninja install
	sudo ln -sf -T root-$(ROOT_TAG) /opt/root

midas/.git/config :
	git clone https://bitbucket.org/tmidas/midas
	git -C midas submodule update --init --recursive
	mkdir -p midas/cmake-build
	ln -s -T $(shell readlink -f -- midas) ~/midas

midas-make : midas/.git/config
	cd midas/cmake-build
	cmake \
	    -DNO_MYSQL=1 \
	    -DNO_NVIDIA=1 \
	    -DNO_OPENCV=1 \
	    -DNO_PGSQL=1 \
	    -DNO_SQLITE=1 \
	    ..
	$(MAKE)

midas-install :
	cd midas/cmake-build
	$(MAKE) install

quartus :
	sudo zypper install --no-confirm \
	    aria2
	cd quartus-install
	./quartus-install.py --download-only 20.1std . a10 a5 m10 m5
	sudo ./quartus-install.py --install-only 20.1std /opt/intelFPGA/20.1 a10 a5 m10 m5
	# jtag udev rules
	sudo cat > /etc/udev/rules.d/51-usbblaster.rules << EOF
	SUBSYSTEMS=="usb", ATTRS{idVendor}=="09fb", ATTRS{idProduct}=="6010", MODE="0666"
	SUBSYSTEMS=="usb", ATTRS{idVendor}=="09fb", ATTRS{idProduct}=="6810", MODE="0666"
	EOF
