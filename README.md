# make-audio-openai-nojq

OpenAI の **gpt-4o-mini-tts** を利用して、日本語ナレーション音声を生成するスクリプトです。  
`jq` を使わずに動作するため、シンプルに利用できます。

---

## jqとは？

`jq` は JSON データをコマンドラインで扱うためのフィルタ/整形ツールです。  
`curl` で取得した JSON を抽出・整形する際によく使われますが、本スクリプトは Python を使って JSON を生成するため、`jq` をインストールする必要はありません。

---

## 特長

- 日本語テキストを自然な音声に変換
- JSON生成に `jq` ではなく Python を使用
- 複数の音声スタイルに対応（`alloy`, `verse`, `shimmer`, `nova`, `fable`, `onyx`, `echo`）
- 出力MP3を **M4A (AAC)** に自動変換（iMovie, Keynote 等で利用しやすい形式）
- デフォルトの読み上げスタイルは「20代前半の明るい女性、自然で親しみやすい声」

---

## 必要環境

- **OpenAI APIキー**  
```bash
export OPENAI_API_KEY=sk-xxxxxxxxxxxxxxxx
```

## 実施手順
1. リポジトリをクローン
```bash
git clone https://github.com/yourname/make-audio-openai-nojq.git
cd make-audio-openai-nojq
```

2. 実行権限を付与
```bash
chmod +x ./make_audio_openai_nojq.sh
```

3. 環境変数を設定
```bash
export OPENAI_API_KEY=sk-xxxxxxxxxxxxxxxx
```

4. 入力テキストを用意

プロジェクト直下に narration.txt を作成してください。
（別名でもOKですが、その場合は後述の引数で指定します）

5. 実行
```bash
# 形式: ./make_audio_openai_nojq.sh [入力txt] [ボイス] [出力ベース名]
./make_audio_openai_nojq.sh narration.txt verse narration
```

6. 出力確認
* 変換ツールがあれば <ベース名>.m4a を生成
* ツールが見つからない場合は MP3 のみ保存されます
* 実行後、完了メッセージが表示されます
```bash
✅ Done. Wrote: narration.m4a (voice: verse)
```
