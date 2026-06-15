require 'tk'
require 'tkextlib/tile' # きれいなテーマ（Ttk）を使用するため

class TreeApp
  def initialize
    @root = TkRoot.new { title "三角法：木と人の位置計算アプリ" }
    @root.geometry("450x450")

    # 計算用変数（TkVariableを使用）
    @distance_var = TkVariable.new("10.0") # 木までの水平距離 (m)
    @angle_var    = TkVariable.new("30.0") # 木の頂点を見上げる仰角 (度)
    @eye_height_var = TkVariable.new("1.6") # 人の目の高さ (m)
    @result_var   = TkVariable.new("ここに結果が表示されます")

    create_widgets
    draw_diagram
  end

  def create_widgets
    # Tk::Tile::LabelFrame に修正することで padding エラーを回避します
    input_frame = Tk::Tile::LabelFrame.new(@root, text: " 入力データ ", padding: 10)
    input_frame.pack(fill: 'x', padx: 10, pady: 10)

    # 水平距離の入力
    TkLabel.new(input_frame, text: "木までの水平距離 (m):").grid(row: 0, column: 0, sticky: 'w', pady: 2)
    TkEntry.new(input_frame, textvariable: @distance_var, width: 10).grid(row: 0, column: 1, sticky: 'e')

    # 仰角の入力
    TkLabel.new(input_frame, text: "見上げる仰角 (度):").grid(row: 1, column: 0, sticky: 'w', pady: 2)
    TkEntry.new(input_frame, textvariable: @angle_var, width: 10).grid(row: 1, column: 1, sticky: 'e')

    # 目の高さの入力
    TkLabel.new(input_frame, text: "人の目の高さ (m):").grid(row: 2, column: 0, sticky: 'w', pady: 2)
    TkEntry.new(input_frame, textvariable: @eye_height_var, width: 10).grid(row: 2, column: 1, sticky: 'e')

    # 計算ボタン
    calc_btn = TkButton.new(@root, text: "位置と高さを計算する", command: proc { calculate })
    calc_btn.pack(pady: 5)

    # 結果表示ラベル
    result_label = TkLabel.new(@root, textvariable: @result_var, justify: 'left', font: 'Helvetica 11 bold')
    result_label.pack(pady: 10)

    # 簡易グラフィック表示用のキャンバス
    @canvas = TkCanvas.new(@root, width: 400, height: 200, bg: 'white')
    @canvas.pack(fill: 'both', expand: true, padx: 10, pady: 10)
  end

  # 計算処理
  def calculate
    # 入力値の取得と数値変換
    d = @distance_var.value.to_f     # 水平距離
    angle_deg = @angle_var.value.to_f # 仰角（度）
    h_eye = @eye_height_var.value.to_f # 目の高さ

    if d <= 0 || angle_deg <= 0 || angle_deg >= 90
      @result_var.value = "エラー: 正しい数値を入力してください\n(角度は0〜90度の間)"
      return
    end

    # 度数法からラジアンに変換
    angle_rad = angle_deg * Math::PI / 180.0

    # 三角法による計算
    # 1. 目の高さから上の、木の高さ部分 (a = d * tan(θ))
    tree_top_from_eye = d * Math.tan(angle_rad)
    # 2. 全体の木の高さ
    total_tree_height = tree_top_from_eye + h_eye
    # 3. 人の目から木の頂点までの直線距離 (斜辺 = d / cos(θ))
    line_of_sight = d / Math.cos(angle_rad)

    # 結果の更新
    @result_var.value = sprintf(
      "【計算結果】\n" \
      "木の総高さ: %.2f m\n" \
      "人と木の直線（視線）距離: %.2f m\n" \
      "（あなたと木は水平に %.2f m 離れています）",
      total_tree_height, line_of_sight, d
    )

    # キャンバスの再描画
    draw_diagram(d, total_tree_height, h_eye)
  end

  # 簡易的な位置関係の描画
  def draw_diagram(d = 10.0, tree_h = 7.37, eye_h = 1.6)
    @canvas.delete('all')

    # 地平線
    @canvas.create(TkcLine, 10, 180, 390, 180, fill: 'gray', width: 2)

    # 人の描画 (左側)
    @canvas.create(TkcLine, 50, 180, 50, 140, fill: 'blue', width: 3) # 体
    @canvas.create(TkcOval, 45, 130, 55, 140, fill: 'blue')           # 頭
    @canvas.create(TkcText, 50, 190, text: "人")

    # 木の描画 (右側)
    @canvas.create(TkcLine, 330, 180, 330, 60, fill: 'brown', width: 6) # 幹
    @canvas.create(TkcOval, 300, 30, 360, 90, fill: 'green', outline: 'green') # 葉
    @canvas.create(TkcText, 330, 190, text: "木")

    # 視線（点線）
    @canvas.create(TkcLine, 50, 140, 330, 60, fill: 'red', dash: '.')
    
    # 補助線（水平視線）
    @canvas.create(TkcLine, 50, 140, 330, 140, fill: 'lightgray', dash: '-')

    # 距離や角度のテキストラベル
    @canvas.create(TkcText, 190, 150, text: "水平距離: #{d}m")
    @canvas.create(TkcText, 100, 130, text: "仰角")
  end
end

# アプリケーションの起動
TreeApp.new
Tk.mainloop
