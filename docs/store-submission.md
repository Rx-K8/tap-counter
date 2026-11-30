# ストア申請手順書（App Store / Google Play）

カウンターアプリ（iOS: SwiftUI、Android: Kotlin + Jetpack Compose）を App Store と Google Play に申請するための手順です。

## 1. プロジェクト構成

| パス | 内容 |
| --- | --- |
| `ios/Counter.xcodeproj` | iOS アプリ（Xcode プロジェクト） |
| `ios/Counter/` | Swift ソース、アセット、文字列カタログ、プライバシーマニフェスト |
| `android/` | Android アプリ（Gradle プロジェクト） |
| `store/google-play/` | Google Play 用のアイコン（512×512）とフィーチャーグラフィック（1024×500） |
| `site/` | サポートページとプライバシーポリシー（GitHub Pages で公開） |
| `android/signing.env` | リリース署名用の 1Password 参照（秘密情報は含まない） |
| `android/scripts/create-upload-key.sh` | アップロード鍵を作成し、1Password に保管するスクリプト |

### 識別子と名前

| 項目 | iOS | Android |
| --- | --- | --- |
| 識別子 | `io.github.rxk8.counter` | `io.github.rxk8.counter` |
| ストアでのアプリ名 | タップカウンター - かんたん数取り | タップカウンター - かんたん数取り |
| 端末での表示名 | タップカウンター（英語環境: Tap Counter） | タップカウンター（英語環境: Tap Counter） |

### アプリの機能

- 複数カウンターの作成・名前変更・削除
- 大きなボタンをタップしてカウント、減算（0 未満にはならない）、確認付きリセット
- 増減幅の切り替え（+1 / +5 / +10）
- 端末内への自動保存（再起動しても値を保持）
- 触覚フィードバック、ダークモード、日本語・英語対応

### ビルド環境

| 項目 | iOS | Android |
| --- | --- | --- |
| ツール | Xcode 26 以降（動作確認: Xcode 27.2） | Android Studio / Gradle 9.3.1 / AGP 9.1.1 |
| 対応 OS | iOS 17.0 以降、iPhone のみ・縦向き | Android 8.0（API 26）以降 |
| ストア要件 | iOS 26 SDK 以降でビルド（2026年4月28日から必須） | targetSdk 36 以上（2026年8月31日から必須） |

## 2. 申請前の準備

1. **識別子**: 上記「識別子と名前」の値を設定済みです。一度公開すると変更できません。
2. **連絡先メールアドレス**: `rxk8.apps@gmail.com`（全アプリ共通。ストアとサポートページで公開されます）。
3. **プライバシーポリシー URL / サポート URL**: `site/` を GitHub Pages（リポジトリ `Rx-K8/tap-counter`）で公開しています。`main` ブランチの `site/` を更新すると自動で再公開されます。
   - サポート URL: `https://rx-k8.github.io/tap-counter/`
   - プライバシーポリシー URL: `https://rx-k8.github.io/tap-counter/privacy-policy.html`

## 3. App Store（iOS）

### 3-1. Xcode の設定

1. `ios/Counter.xcodeproj` を Xcode で開きます。
2. ターゲット「Counter」→ Signing & Capabilities で、Team に自分の Apple Developer アカウントを選択します（Automatically manage signing は有効のまま）。
3. Bundle Identifier が `io.github.rxk8.counter` になっていることを確認します。
4. バージョンは General → Identity の Version（`1.0.0`）と Build（`1`）で管理します。再アップロードのたびに Build を増やします。

暗号化の輸出コンプライアンスは `ITSAppUsesNonExemptEncryption = NO` を設定済みのため、アップロード時の質問は省略されます。

### 3-2. App Store Connect でアプリを作成

1. [App Store Connect](https://appstoreconnect.apple.com/) → アプリ → 「＋」→ 新規 App。
2. プラットフォーム: iOS、名前、プライマリ言語: 日本語、バンドル ID（Xcode で設定した値）、SKU（任意の管理用文字列、例: `counter-ios-001`）を入力します。

### 3-3. ビルドのアップロード

1. Xcode の実行先を「Any iOS Device (arm64)」にします。
2. Product → Archive。
3. Organizer → Distribute App → App Store Connect → Upload。
4. 数分〜数十分で App Store Connect の「TestFlight」タブにビルドが表示されます。必要に応じて TestFlight で実機確認します。

### 3-4. ストア情報の入力

| 項目 | 入力内容 |
| --- | --- |
| スクリーンショット | 6.9 インチ（1320×2868 など）を 1〜10 枚。iPhone 17 Pro Max シミュレータで撮影できます。iPhone 専用のため iPad 用は不要です。 |
| プロモーション用テキスト / 説明 / キーワード | 下記「6. ストア掲載文の案」を参照 |
| サポート URL / プライバシーポリシー URL | 「2. 申請前の準備」で用意した URL |
| カテゴリ | ユーティリティ |
| App のプライバシー | 「データを収集しない」を選択 |
| 年齢制限指定 | 質問にすべて「なし」で回答 |
| 価格 | 無料 |
| 審査用情報 | ログイン不要のため、連絡先のみ入力 |

すべて入力したら、ビルドを選択して「審査へ提出」します。審査は通常 24〜48 時間程度です。

### 3-5. 審査上の注意

- 審査ガイドライン 4.2（最低限の機能）に該当しないよう、複数カウンター・増減幅・保存などの機能を実装しています。説明文とスクリーンショットでも、これらの機能が伝わるようにします。
- 既存のカウンターアプリと酷似した名前やアイコンは避けます（ガイドライン 4.1）。

## 4. Google Play（Android）

### 4-1. アップロード鍵の作成（初回のみ）

次のスクリプトを実行します。1Password に保管庫「TapCounter」を作成し、自動生成したパスワードで `android/upload-keystore.jks` を作成して、鍵ファイルのバックアップも同じ保管庫に保存します。パスワードは画面にもファイルにも出力されません。

```bash
android/scripts/create-upload-key.sh
```

1Password に保存される項目:

| 項目 | 内容 |
| --- | --- |
| `android-upload-key`（パスワード） | キーストアと鍵のパスワード、鍵のエイリアス（`upload`） |
| `upload-keystore.jks`（ドキュメント） | 鍵ファイルのバックアップ |

`upload-keystore.jks` は `.gitignore` 済みで、Git には含めません。PC を移行したときは 1Password のドキュメントから `android/` に復元します。

Google Play App Signing を使うため、この鍵はアップロード用です。紛失しても Play Console からリセットを申請できます。

### 4-2. リリース用 App Bundle の作成

署名用のパスワードは `op run` で 1Password から読み込みます（`android/signing.env` には参照先だけが書かれています）。

```bash
cd android && op run --env-file=signing.env -- ./gradlew bundleRelease
```

出力先: `android/app/build/outputs/bundle/release/app-release.aab`

更新のたびに `android/app/build.gradle.kts` の `versionCode` を増やします。

### 4-3. Play Console でアプリを作成

1. [Play Console](https://play.google.com/console) → アプリを作成。
2. アプリ名、デフォルトの言語（日本語）、アプリ / ゲーム: アプリ、無料 / 有料: 無料を選択し、宣言に同意します。

### 4-4. アプリのコンテンツ（ポリシー申告）

| 項目 | 回答 |
| --- | --- |
| プライバシー ポリシー | 公開した URL |
| 広告 | 広告なし |
| アプリのアクセス権 | すべての機能が制限なしで利用可能 |
| コンテンツのレーティング | アンケートに回答（暴力等はすべて「いいえ」） |
| ターゲット ユーザー | 13 歳以上を推奨（子ども向けにすると「ファミリー」ポリシーの追加要件が発生します） |
| データ セーフティ | データの収集・共有なし |
| 政府機関のアプリ / 金融機能 / ヘルス | 該当なし |

### 4-5. ストアの掲載情報

| 項目 | 内容 |
| --- | --- |
| アプリ名（30 文字以内） / 簡単な説明（80 文字以内） / 詳しい説明 | 下記「6. ストア掲載文の案」を参照 |
| アプリアイコン | `store/google-play/icon-512.png` |
| フィーチャー グラフィック | `store/google-play/feature-graphic-1024x500.png` |
| スマートフォンのスクリーンショット | 2〜8 枚（9:16、1080×1920 以上を推奨）。エミュレータで撮影できます。 |
| カテゴリ | ツール |

### 4-6. テストと製品版公開

- **個人のデベロッパー アカウント（2023年11月13日以降に作成）** は、製品版を公開する前に「クローズド テスト」を **12 人以上のテスター** で **14 日間以上継続** して実施する必要があります。その後、Play Console のダッシュボードから製品版へのアクセスを申請します。
- 組織アカウント、または上記日付より前に作成した個人アカウントは、この要件の対象外です。
- 手順: テスト → クローズド テスト → トラックを作成 → AAB をアップロード → テスター（Google グループまたはメールリスト）を登録 → 審査へ送信。

## 5. 公開後の更新手順

| 手順 | iOS | Android |
| --- | --- | --- |
| バージョン番号 | Version と Build を更新 | `versionName` と `versionCode` を更新 |
| ビルド | Archive → Upload | `op run --env-file=signing.env -- ./gradlew bundleRelease` |
| 申請 | App Store Connect で新バージョンを作成して提出 | 製品版トラックで新しいリリースを作成 |

## 6. ストア掲載文の案

### 日本語

- アプリ名: タップカウンター - かんたん数取り（App Store / Google Play とも 30 文字以内）
- サブタイトル（App Store、30 文字以内）: 大きなボタンで数えるカウンター
- 簡単な説明（Google Play、80 文字以内）: 大きなボタンをタップするだけ。複数のカウンターを保存できるシンプルな数取りアプリ。
- キーワード（App Store、100 文字以内）: カウンター,数取り,カウント,計数,集計,タリー,回数,記録,シンプル

説明文:

```text
画面いっぱいの大きなボタンをタップするだけで数を数えられる、シンプルなカウンターアプリです。

■ 主な機能
・タップでカウント、減算、リセット
・複数のカウンターを作成して名前を付けて管理
・増減幅を +1 / +5 / +10 から選択
・数値は自動で保存され、アプリを閉じても消えません
・タップに合わせた触覚フィードバック
・ダークモード対応

■ こんな場面に
・来場者数や通行量の計測
・筋トレや練習の回数記録
・在庫や持ち物の数取り
・ゲームの得点管理

広告なし、データ収集なし。すべてのデータは端末内にのみ保存されます。
```

### English

- App name: Tap Counter - Easy Tally
- Subtitle: Count with one big button
- Short description: Tap one big button to count. Save multiple counters in a simple tally app.
- Keywords: counter,tally,count,clicker,tracker,score,reps,inventory,simple

Description:

```text
A simple counter app: tap the big button that fills the screen to count.

Features
- Tap to count, decrease, or reset
- Create and name multiple counters
- Choose a step of +1, +5, or +10
- Values are saved automatically
- Haptic feedback on every tap
- Dark mode support

Great for
- Counting visitors or traffic
- Tracking workout reps or practice
- Taking inventory
- Keeping score in games

No ads and no data collection. All data stays on your device.
```

## 7. 日本のみで公開する場合の注意

### 配信地域の設定

- App Store Connect: 「価格および配信状況」で、配信する国・地域を日本のみにします。
- Play Console: 「製品版」→「国 / 地域」で日本のみを追加します（テストトラックも同様に設定します）。
- EU で配信しない場合、EU デジタルサービス法（DSA）のトレーダー情報（住所・電話番号）の公開は不要です。

### ストアで公開される情報

| ストア | 公開される情報 |
| --- | --- |
| App Store（個人登録） | 販売元として Apple Developer に登録した法的氏名（本名） |
| Google Play（個人アカウント） | デベロッパー名（任意に設定可）と連絡先メールアドレス。有料アプリや課金を提供すると住所も表示されます。 |

### 関係する法律

| 法律 | 本アプリでの扱い |
| --- | --- |
| 個人情報保護法 | 個人情報を取得しないため、プライバシーポリシーに記載したとおりの運用であれば大きな義務は生じません。 |
| 電気通信事業法（外部送信規律） | 現状は外部送信がないため対象外です。アクセス解析や広告の SDK を追加する場合は、送信される情報と送信先の公表が必要になる可能性があります。 |
| 特定商取引法 | 無料かつ課金なしの場合は、通常は表示義務の対象外です。有料化・アプリ内課金を始める場合は「特定商取引法に基づく表記」を検討します。 |
| 商標法 | アプリ名やアイコンが他者の登録商標と紛らわしくないか、[J-PlatPat](https://www.j-platpat.inpit.go.jp/) で確認します。 |
| 税法 | 無料配信では収入が発生しません。収益化した場合は所得として申告が必要になります。 |

機能を追加したり収益化したりする場合は、データセーフティ（Google Play）、App のプライバシー（App Store）、プライバシーポリシーも合わせて更新します。
