# ストア申請手順書（App Store / Google Play）

カウンターアプリ（iOS: SwiftUI、Android: Kotlin + Jetpack Compose）を App Store と Google Play に申請するための手順です。

## 1. プロジェクト構成

| パス | 内容 |
| --- | --- |
| `ios/Counter.xcodeproj` | iOS アプリ（Xcode プロジェクト） |
| `ios/Counter/` | Swift ソース、アセット、文字列カタログ、プライバシーマニフェスト |
| `android/` | Android アプリ（Gradle プロジェクト） |
| `store/app-store/` | App Store 用のスクリーンショット（1320×2868、`1206x2622/` に 1206×2622 版） |
| `store/google-play/` | Google Play 用のアイコン（512×512）、フィーチャーグラフィック（1024×500）、スクリーンショット（`screenshots/`、1080×1920） |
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
4. バージョンは General → Identity の Version（`1.0.0`）と Build で管理します。一度アップロードした Build 番号は再利用できないため、再アップロードのたびに Build を増やします（1.0.0 の初回提出はビルド 3。ビルド 1・2 は社内テスト専用でアップロードしてしまったため使用していません）。

暗号化の輸出コンプライアンスは `ITSAppUsesNonExemptEncryption = NO` を設定済みのため、アップロード時の質問は省略されます。

### 3-2. App Store Connect でアプリを作成

1. [App Store Connect](https://appstoreconnect.apple.com/) → アプリ → 「＋」→ 新規 App。
2. プラットフォーム: iOS、名前、プライマリ言語: 日本語、バンドル ID（Xcode で設定した値）、SKU（任意の管理用文字列）を入力します。SKU はアカウント内でアプリごとに一意である必要があり、後から変更できないため、バンドル ID と同じ `io.github.rxk8.counter` を使います。

### 3-3. ビルドのアップロード

1. Xcode の実行先を「Any iOS Device (arm64)」にします。
2. Product → Archive。
3. Archive が完了すると Organizer が開きます。対象の Archive（例: `1.0.0 (3)`）を選び、「Distribute App」を押します。
4. 配布方法の一覧で **「App Store Connect」** を選び、「Distribute」を押します。
   - 一覧では「TestFlight Internal Only」が選択された状態で開くことがあります。このまま進めると社内テスト専用のビルドになり、App Store の審査に提出できません。
   - 選択中の項目の説明文が、TestFlight と App Store で配布する旨の内容になっていることを確認してから進めます。
   - 初回は Apple Distribution 証明書が自動で作成されます。キーチェーンへのアクセスを求められた場合は、Mac のログインパスワードを入力して許可します。
   - Xcode Cloud の案内が表示された場合は、使わないため閉じて構いません。
5. 「Uploaded to Apple」と表示されれば完了です。5〜30 分ほどで処理が終わり、App Store Connect の「TestFlight」タブにビルドが表示されます。
6. TestFlight タブで、ビルド番号の下に「内部」と表示されていないことを確認します。「内部」と表示されるビルドは社内テスト専用で、バージョンのページで選択できません。その場合は Build を増やして Archive からやり直します。

### 3-4. ストア情報の入力

| 項目 | 入力内容 |
| --- | --- |
バージョンのページ（「配信」→「iOS アプリ」の対象バージョン）:

| 項目 | 入力内容 |
| --- | --- |
| スクリーンショット | 「アプリプレビューとスクリーンショット」タブの「Dynamic Island 搭載 iPhone（中型ディスプレイ）」に `store/app-store/1206x2622/` の 4 枚をアップロードします。この枠が受け付けるのは 1179×2556 または 1206×2622 で、1320×2868 の画像はアップロードできません。ほかの画面サイズには自動で縮小して使われます。iPhone 専用のため、iPhone Duo・iPad・Apple Watch は空欄にします。 |
| プロモーション用テキスト / 概要 / キーワード | 下記「6. ストア掲載文の案」を参照 |
| サポート URL | 「2. 申請前の準備」で用意した URL。マーケティング URL は空欄 |
| バージョン | `1.0.0`（Xcode の Version と一致させます） |
| 著作権 | `2026 Rx-K8` |
| ビルド | 処理が完了したビルドを「＋」から選択 |
| App Review に関する情報 | 「サインインが必要です」のチェックを外し、連絡先（姓名・電話番号・メール）を入力します。電話番号は `+81` から入力します。メモは下記のとおりです。 |
| バージョンのリリース | 「自動でリリース」なら承認後すぐに公開、「手動でリリース」なら承認後に自分で公開します |

App Review 向けのメモは「3-6. 審査で追加情報を求められた場合」の英文をそのまま入力します。初回の提出では短いメモ（ログイン不要・通信なし）だけを入力したところ、ガイドライン 2.1 の追加情報要求で差し戻されました。最初から 3-6 の内容と実機の画面収録を添えておくと、この差し戻しを避けやすくなります。

そのほかのページ:

| ページ | 入力内容 |
| --- | --- |
| アプリ情報 | サブタイトルは「6. ストア掲載文の案」を参照。カテゴリ（プライマリ）はユーティリティ、セカンダリは空欄。コンテンツ配信権は「いいえ」（第三者のコンテンツを含まない） |
| アプリ情報 → 年齢制限 | ステップ 1〜6 の質問にすべて「なし」または「いいえ」で回答し、算出結果が「4+」になることを確認します。ステップ 7 の「年齢カテゴリと上書き」は「該当なし」、年齢適合性 URL は空欄にします（「子ども向け」を選ぶとキッズカテゴリの厳しい審査対象になります） |
| アプリのプライバシー | プライバシーポリシー URL を入力し、データの収集は「いいえ、このアプリからデータを収集しません」を選択して保存します。最後に右上の「公開」を押して確定します |
| 価格および配信状況 | 価格は日本（JPY）基準で ¥0。配信状況は日本のみを選択し、「今後 App Store に追加されるすべての国または地域」はオフにします。Apple シリコン搭載 Mac と Apple Vision Pro での配信はオフ、配信方法は「公開」にします |

すべて入力したら、バージョンのページでビルドを選択して保存し、「審査用に追加」→「審査に提出」の順に進めます。審査は通常 24〜48 時間程度です。

App Store Connect に表示される中国本土向けのお知らせ（セキュリティアセスメント、AIGC サービスに関する申告）は、中国本土で配信しないため対応不要です。

### 3-5. 審査上の注意

- 審査ガイドライン 4.2（最低限の機能）に該当しないよう、複数カウンター・増減幅・保存などの機能を実装しています。説明文とスクリーンショットでも、これらの機能が伝わるようにします。
- 既存のカウンターアプリと酷似した名前やアイコンは避けます（ガイドライン 4.1）。

### 3-6. 審査で追加情報を求められた場合（ガイドライン 2.1）

2026年11月30日の初回提出（1.0.0、ビルド 3）は「Guideline 2.1 - Information Needed - New App Submission」で差し戻されました。これは不具合や規約違反の指摘ではなく、アプリの内容を説明する資料の提出依頼です。次の 2 点を用意して再提出します。

#### 実機での画面収録

Apple は「最新 OS の実機で収録し、アプリの起動から始まり、通常の操作の流れを示す動画」を求めています。本アプリにはアカウント、ユーザー投稿、課金がないため、それらの操作を収録する必要はありません。

1. iPhone を最新の iOS に更新します（設定 → 一般 → ソフトウェアアップデート）。
2. 提出したビルドを TestFlight で iPhone にインストールします（App Store Connect の「TestFlight」タブで自分を内部テスターに追加し、iPhone の TestFlight アプリからインストール）。収録前にいったん削除して入れ直すと、初回起動の状態から収録できます。
3. 設定 → コントロールセンターに「画面収録」を追加します。
4. ホーム画面でコントロールセンターから収録を開始し、次の順に操作します（1〜2 分程度）。
   1. ホーム画面でアイコンをタップして起動する
   2. 一覧の「カウンター」を開き、大きなボタンを数回タップする
   3. 「減らす」をタップし、「リセット」→ 確認ダイアログで「リセット」をタップする
   4. 右上の「編集」で名前を変更し、増減幅を「+5」にして保存し、数回タップする
   5. 一覧に戻り、「＋」で新しいカウンターを追加して数回タップする
   6. 一覧で左上の「編集」から並べ替え、スワイプでカウンターを削除する
   7. アプリを終了（App スイッチャーで上にスワイプ）し、再起動して値が保持されていることを示す
5. 収録を停止します。動画は「写真」に保存されます。
6. App Store Connect のバージョンのページ →「App Review に関する情報」の添付ファイル欄に動画をアップロードします。添付欄にアップロードできない場合は、審査の差し戻しページ（App Review）の返信に動画を添付します。

#### App Review に関する情報のメモ

審査担当者が読みやすいよう英語で記入します。収録に使う iPhone は、必ず最新の iOS に更新しておきます。

```text
Thank you for reviewing Tap Counter. Below is the information requested under Guideline 2.1.

1. Screen recording
A screen recording captured on a physical iPhone running the latest version of iOS is attached to this submission. It begins with launching the app from the Home Screen and shows the typical user flow: counting, decreasing, resetting, editing a counter's name and step, adding, reordering and deleting counters, and relaunching the app to show that values are kept.
The app has no account registration or login, no user-generated content shared with other users, and no paid content or In-App Purchases, so there are no such flows to show.

2. Purpose and target audience
Tap Counter is a simple digital tally counter. Users tap one large on-screen button to count things such as visitors, workout reps, inventory items, or game scores. It replaces a mechanical hand tally counter: the button is large enough to hit without looking, several named counters can be kept at once, and values are saved automatically. It is intended for general users of all ages in Japan.

3. How to access the main features
No login, setup, demo account, or sample files are required. All features are available immediately after launch.
- On first launch, one counter named "カウンター" (Counter) is shown in the list. Tap it to open it.
- Tap the large button to increase the count. Tap "減らす" (Decrease) to decrease it (it never goes below 0) and "リセット" (Reset) to reset it to 0 after a confirmation.
- Tap "編集" (Edit) in the top-right corner to rename the counter and choose a step of +1, +5, or +10.
- On the list screen, tap "+" to add a counter, swipe left on a row to delete it, and tap "編集" (Edit) in the top-left corner to reorder or delete counters.
- All values are saved on the device and kept after the app is closed.
The interface is shown in Japanese or English depending on the device language.

4. External services
None. The app uses only Apple system frameworks (SwiftUI and Foundation). It makes no network connections and uses no third-party SDKs, analytics, advertising, authentication, payment, or AI services. All data is stored locally on the device.

5. Regional differences
The app is distributed only in Japan. Its features and content are the same in every region and do not depend on the device's region or location.

6. Regulated industry or third-party material
Not applicable. The app does not operate in a regulated industry and does not include any protected third-party content. All text, icons, and images were created by the developer or are standard Apple system symbols.
```

メモと動画を入力したら、差し戻しページで返信するか、バージョンのページから「審査に提出」で再提出します。ビルドを変更していない場合、新しいビルドのアップロードは不要です。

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
| スマートフォンのスクリーンショット | `store/google-play/screenshots/` の 4 枚（1080×1920） |
| カテゴリ | ツール |

### 4-6. テストと製品版公開

- **個人のデベロッパー アカウント（2023年11月13日以降に作成）** は、製品版を公開する前に「クローズド テスト」を **12 人以上のテスター** で **14 日間以上継続** して実施する必要があります。その後、Play Console のダッシュボードから製品版へのアクセスを申請します。
- 組織アカウント、または上記日付より前に作成した個人アカウントは、この要件の対象外です。
- 手順: テスト → クローズド テスト → トラックを作成 → AAB をアップロード → テスター（Google グループまたはメールリスト）を登録 → 審査へ送信。
- テスターの登録には Google グループ（`tapcounter-testers@googlegroups.com`）を使います。設定は「検索: ウェブ上のすべてのユーザー」「参加: 誰でも参加できる」とし、会話の閲覧・投稿・メンバーの表示はグループ マネージャーのみに限定します。
- テスターは「グループに参加 → オプトイン用リンクからテスターになる → Play ストアからインストール」の順で参加します。オプトイン用リンクは、クローズド テストのリリースが審査を通過すると表示されます。
- テスターは実在する別々の人である必要があります。自分で作成した複数のアカウントで人数を満たすことは規約違反となり、アカウント停止のおそれがあります。
- クローズド テストのリリースノートは、テスターにのみ表示されます。ただし、同じリリースを製品版に昇格するとリリースノートもそのままコピーされるため、昇格時にテスター向けの記載（試してほしい点など）を削除し、一般ユーザー向けの内容に書き換えます。

## 5. 公開後の更新手順

| 手順 | iOS | Android |
| --- | --- | --- |
| バージョン番号 | Version と Build を更新 | `versionName` と `versionCode` を更新 |
| ビルド | Archive → Distribute App →「App Store Connect」 | `op run --env-file=signing.env -- ./gradlew bundleRelease` |
| 申請 | App Store Connect で新バージョンを作成して提出 | 製品版トラックで新しいリリースを作成 |

## 6. ストア掲載文の案

### 日本語

- アプリ名: タップカウンター - かんたん数取り（App Store / Google Play とも 30 文字以内）
- サブタイトル（App Store、30 文字以内）: 大きなボタンで数えるカウンター
- プロモーション用テキスト（App Store、170 文字以内）: 大きなボタンをタップするだけで数えられるシンプルなカウンター。複数のカウンターを名前付きで保存できます。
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
