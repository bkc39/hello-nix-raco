{ pkgs }:
{
  threading = pkgs.fetchFromGitHub {
    owner = "lexi-lambda";
    repo = "threading";
    rev = "e79cfe551740baf9f696f452d7507a6f2ed00a05";
    hash = "sha256-9iTG6eR+WsGoIClOFQyiMXeJsI220SkNvh75lh4SslM=";
  };

  pprint-compact = pkgs.fetchFromGitHub {
    owner = "sorawee";
    repo = "pprint-compact";
    rev = "9a85add8e67bc94e37932693c2c1e6f368722427";
    hash = "sha256-O18GCoVKqyKgy8DAfQacC2pFlrPnNpwkkMm6QF2hwWo=";
  };

  pretty-expressive = pkgs.fetchFromGitHub {
    owner = "sorawee";
    repo = "pretty-expressive";
    rev = "0984931c6f8ff32921dd477c875127de7600dfd5";
    hash = "sha256-5WokTHS90pYo5ltJEWX5MIMyUWr2AlRU/W2bznLQ74U=";
  };

  fmt = pkgs.fetchFromGitHub {
    owner = "sorawee";
    repo = "fmt";
    rev = "002818ec08ad6e5e01f79e6209b69203581d6adc";
    hash = "sha256-/oLq5WPpK/OO3ED7PBKTMCjDxTBy8+ZjoL/WPPC1zlU=";
  };

  review = pkgs.fetchFromGitHub {
    owner = "Bogdanp";
    repo = "racket-review";
    rev = "745fa125fa735e59baa6ad1eca862999b282104b";
    hash = "sha256-zOzwH2HhApwptqNf7XaJGa+Tl8qdAJ5W9mrcld+vEic=";
  };

  fancy-app = pkgs.fetchFromGitHub {
    owner = "samth";
    repo = "fancy-app";
    rev = "f451852164ee67e3e122f25b4bce45001a557045";
    hash = "sha256-2DdngIyocn+CrLf4A4yO9+XJQjIxzKVpmvGiNuM7mTQ=";
  };

  guard = pkgs.fetchFromGitHub {
    owner = "jackfirth";
    repo = "guard";
    rev = "c86ee57d3fc13eed689102b733702ed1162da681";
    hash = "sha256-Vtcgb9LbaiBkF2ixIwXnQ78rIoou5mYDoy1R6tyz5d8=";
  };

  rebellion = pkgs.fetchFromGitHub {
    owner = "jackfirth";
    repo = "rebellion";
    rev = "8f3fc46740918205c0a293ad58dd9a8094ef3f51";
    hash = "sha256-xp65LaSuJopJQHuXq22eT7Qe2VL/grbmV9Zxhc+g6UA=";
  };

  br-parser-tools = pkgs.fetchzip {
    url = "https://gitlab.com/mbutterick/br-parser-tools/-/archive/95b7c69cf9d660a51abf4742378b9adb7100d25a/br-parser-tools-95b7c69cf9d660a51abf4742378b9adb7100d25a.tar.gz";
    hash = "sha256-and0y3rBjXwmgaEwwXzJOTgX/wCSY0uUfB3+U4JLTrk=";
  };

  brag = pkgs.fetchzip {
    url = "https://gitlab.com/mbutterick/brag/-/archive/30cbf95e6a717e71fb8bda6b15a7253aed36115a/brag-30cbf95e6a717e71fb8bda6b15a7253aed36115a.tar.gz";
    hash = "sha256-NJctskWDoBNRdBMDklALkMAPKT4A7on8pu6X3Q6NheE=";
  };

  resyntax = pkgs.fetchFromGitHub {
    owner = "jackfirth";
    repo = "resyntax";
    rev = "4d3ff74588916912e5086ce7de9e9eaf08ac67b6";
    hash = "sha256-hgotgFrymk3gKkLQDsNvv3nyu6iACThYykdIV9iH7xI=";
  };
}
