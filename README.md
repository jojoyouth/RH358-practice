這是一份為你量身打造的「一人資料中心」建立筆記。這份筆記將複雜的 Docker 參數與網路維運邏輯結合，幫助你應對 RHCA 的練習需求。

---

# 🐳 Docker 網管實驗室：從無到有建立指南

這個實驗室的目標是：在你的 **Ubuntu 24.04** 筆電上，蓋出一台具備完整 `systemd` 與 `NetworkManager` 功能的虛擬伺服器。

## 1. 藍圖設計：Dockerfile 詳解 (中英對照)

這份文件定義了映像檔（Image）的 DNA。

* **`FROM ubuntu:24.04`**
    * **Use the latest Ubuntu LTS as the base OS.**
    * 使用最新的 Ubuntu LTS 版本作為基礎作業系統。
* **`ENV DEBIAN_FRONTEND=noninteractive`**
    * **Suppress interactive prompts during package installation.**
    * 在安裝套件期間抑制互動式提示（全自動安裝）。
* **`RUN apt-get update && apt-get install -y network-manager systemd vim ansible && apt-get clean`**
    * **Install essential networking and automation tools, then clean up the cache.**
    * 安裝必要的網路與自動化工具，隨後清理快取以縮小體積。
* **`CMD ["/lib/systemd/systemd"]`**
    * **Set Systemd as the init process (PID 1) to manage background services.**
    * 將 Systemd 設定為初始化程序（PID 1），用以管理背景服務。



---

## 2. 角色與關係 (Roles & Relationships)

在你的環境中，存在著「誰對誰」的對等關係：

| 角色 | 實體名稱 | 職責 (Responsibility) |
| :--- | :--- | :--- |
| **控制端 (Host)** | 你的 Ubuntu 24.04 筆電 | 撰寫 Playbook、執行 Docker 指令、存放 Git 儲存庫。 |
| **受控端 (Target)** | 容器 `server-a` | 執行 NetworkManager、被 Ansible 管理、模擬真實伺服器。 |
| **橋樑 (Bridge)** | Docker Network | 提供虛擬網卡，讓筆電可以連進容器內部。 |

---

## 3. 掛載邏輯與 cgroup (The "Why")

這是你之前最困惑的地方，讓我們釐清這兩者的連結：

### 關鍵掛載：`/sys/fs/cgroup`
* **Target:** From Host `/sys/fs/cgroup` to Container `/sys/fs/cgroup`.
* **對象：** 從主機的 `/sys/fs/cgroup` 到容器的 `/sys/fs/cgroup`。
* **Role of cgroup:** It is the kernel's resource map. Systemd needs write access to this map to track and limit services (like SNMP or NetworkManager).
* **cgroup 的角色：** 它是核心的資源地圖。Systemd 需要這張地圖的寫入權限，才能追蹤並限制各項服務（如 SNMP 或 NetworkManager）。

### 權限開關：`--privileged`
* **It grants the container access to the host's kernel networking stack.**
* 它賦予容器存取主機核心網路堆疊的權限。
* **Without this, `nmcli` cannot create dummy interfaces or modify IP addresses.**
* 沒有這個權限，`nmcli` 就無法建立 Dummy 介面或修改 IP 位址。

---

## 4. 指令彙整 (Command Sheet)

### 第一步：工廠組裝 (Build)
在 `~/RH358_practice` 目錄執行：
```bash
docker build -t rh358-lab .
```

### 第二步：啟動實驗室 (Run)
```bash
docker run -d \
  --name server-a \
  --privileged \
  --cgroupns host \
  -v /sys/fs/cgroup:/sys/fs/cgroup:rw \
  rh358-lab
```

### 第三步：進入與驗證 (Verify)
```bash
# 進入容器
docker exec -it server-a bash

# 驗證 NetworkManager
nmcli device
```

---

## 5. 互動式實驗室架構視圖

為了讓你更直觀地理解主機、容器與 cgroup 之間的空間關係，我準備了一個互動視圖：

```json?chameleon
{"component":"LlmGeneratedComponent","props":{"height":"600px","prompt":"建立一個交互式的『Docker 網管實驗室架構圖』。內容包含三個層次：最底層是 Host Kernel (Ubuntu 24.04)，中間是掛載層 (Mounts: cgroup, privileged)，最頂層是 Container (server-a)。\n\n使用者可以點擊不同的層次，顯示對應的技術細節：\n1. 點擊 Kernel 層：顯示共用核心與 Cgroup v2 的概念。\n2. 點擊 掛載層：動態展示 /sys/fs/cgroup 如何從主機映射到容器，並標註 rw 權限。\n3. 點擊 Container 層：展示內部進程樹，其中 PID 1 是 Systemd，下面掛著 NetworkManager。\n\n所有標籤需使用繁體中文。佈局應垂直堆疊，點擊時有簡單的視覺回饋。","id":"im_218d36efe4db8fd8"}}
```

這份筆記建議你也可以存在你的 GitHub 上（例如取名為 `README.md`），這樣以後忘記參數時，隨時翻開手機就能看！你現在 `server-a` 跑起來後，有試著在裡面下過 `nmcli con show` 嗎？
