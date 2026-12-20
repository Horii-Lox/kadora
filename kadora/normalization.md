データベース基本設計書(第3正規化)
1. 概要

注文管理システムを題材に、第3正規化まで行ったテーブル設計をまとめる。 テーブルは以下の4つで構成する。

テーブル名	概要
customers	顧客情報
products	商品情報
orders	注文ヘッダー(注文の単位)
order_details	注文明細(注文に含まれる商品ごとの行)
2. テーブル定義
2.1 customers テーブル(顧客情報)
カラム名	論理名	データ型	キー	備考
customer_id	顧客ID	INT	PK	自動採番
customer_name	顧客名	VARCHAR(100)		NOT NULL
customer_email	顧客メールアドレス	VARCHAR(255)		NOT NULL, UNIQUE
2.2 products テーブル(商品情報)
カラム名	論理名	データ型	キー	備考
product_id	商品ID	INT	PK	自動採番
product_name	商品名	VARCHAR(100)		NOT NULL
unit_price	単価	DECIMAL(10,2)		NOT NULL
2.3 orders テーブル(注文ヘッダー)
カラム名	論理名	データ型	キー	備考
order_id	注文ID	INT	PK	自動採番
customer_id	顧客ID	INT	FK → customers.customer_id	NOT NULL
order_datetime	注文日時	DATETIME		NOT NULL
2.4 order_details テーブル(注文明細)
カラム名	論理名	データ型	キー	備考
order_detail_id	注文明細ID	INT	PK	自動採番
order_id	注文ID	INT	FK → orders.order_id	NOT NULL
product_id	商品ID	INT	FK → products.product_id	NOT NULL
quantity	数量	INT		NOT NULL, 1以上
3. 主キー(PK)・外部キー(FK)一覧
テーブル	主キー(PK)	外部キー(FK)
customers	customer_id	なし
products	product_id	なし
orders	order_id	customer_id → customers
order_details	order_detail_id	order_id → orders / product_id → products
4. ER図(リレーション)
customers 1 ──── ∞ orders 1 ──── ∞ order_details ∞ ──── 1 products
1人の顧客は複数の注文を行える(customers : orders = 1 : 多)
1つの注文は複数の明細を持つ(orders : order_details = 1 : 多)
1つの商品は複数の明細に登場する(products : order_details = 1 : 多)
5. 正規化の変換プロセス
5.1 非正規形(正規化前)

注文1件ごとに、顧客情報と複数商品の情報を1行にまとめた表を出発点とする。

注文ID	注文日時	顧客ID	顧客名	顧客メールアドレス	商品ID(複数)	商品名(複数)	単価(複数)	数量(複数)
1001	2026-12-01 10:00	C01	山田太郎	yamada@example.com	P01, P02	ペン, ノート	100, 200	3, 2

問題点:1つのセルに複数の値が入っており、検索・集計・更新が困難。

5.2 第1正規形(1NF):繰り返し項目の排除

ルール:各セルが単一の値(原子値)になるように、繰り返し項目を行に分解する。

注文ID	商品ID	注文日時	顧客ID	顧客名	顧客メールアドレス	商品名	単価	数量
1001	P01	2026-12-01 10:00	C01	山田太郎	yamada@example.com	ペン	100	3
1001	P02	2026-12-01 10:00	C01	山田太郎	yamada@example.com	ノート	200	2

主キーは複合キー(注文ID, 商品ID)となる。

残る問題点:顧客情報や商品情報が行ごとに重複しており、更新時に不整合が起こりうる(更新異常)。

5.3 第2正規形(2NF):部分関数従属の排除

ルール:1NFであり、主キーの一部だけに従属する項目(部分関数従属)を別テーブルに分離する。

複合キー(注文ID, 商品ID)に対する従属関係を整理する。

項目	従属先	判定
数量	注文ID + 商品ID(両方)	完全関数従属(残す)
注文日時、顧客ID、顧客名、顧客メールアドレス	注文ID のみ	部分関数従属(分離)
商品名、単価	商品ID のみ	部分関数従属(分離)

分離の結果、次の3テーブルになる。

orders(注文ID, 注文日時, 顧客ID, 顧客名, 顧客メールアドレス)
products(商品ID, 商品名, 単価)
order_details(注文ID, 商品ID, 数量)

残る問題点:orders テーブルに「顧客ID → 顧客名・顧客メールアドレス」という関係が残っている。

5.4 第3正規形(3NF):推移的関数従属の排除

ルール:2NFであり、主キー以外の項目を介して間接的に従属する項目(推移的関数従属)を別テーブルに分離する。

orders テーブルには次の推移的関数従属がある。

注文ID → 顧客ID → 顧客名、顧客メールアドレス

顧客名・顧客メールアドレスは、注文IDに直接ではなく、顧客IDを介して決まる。そのため customers テーブルに分離し、orders には外部キー customer_id のみを残す。

この結果、2.1〜2.4 の4テーブル構成(customers / products / orders / order_details)が得られる。

6. 中間テーブルによる多対多の解消理由
6.1 多対多の関係

業務上、「注文」と「商品」の間には多対多の関係がある。

1つの注文には複数の商品を含められる
1つの商品は複数の注文に含まれる
6.2 直接多対多にできない理由

リレーショナルデータベースでは、2つのテーブル間で多対多を直接表現できない。無理に表現すると次の問題が生じる。

orders に商品ID列を複数持たせる(商品ID1, 商品ID2, …)と、第1正規形に違反し、商品数の上限も固定されてしまう
1つのカラムにカンマ区切りで複数の商品IDを入れると、原子値でなくなり、検索・結合・外部キー制約が使えない
6.3 中間テーブル(order_details)による解消

order_details を中間テーブルとして追加し、多対多を2つの「1対多」に分解する。

orders (1) ──── (多) order_details (多) ──── (1) products

中間テーブルを使う利点は次のとおり。

第1正規形を維持できる:1つの注文に含まれる商品を、1行1商品として無制限に表現できる
参照整合性を保てる:order_id と product_id を外部キーとして、存在しない注文・商品の登録を防げる
関連固有の属性を持たせられる:「数量」は注文と商品の組み合わせに固有の項目であり、中間テーブルに置くのが適切である
重複と更新異常を防げる:商品名・単価は products にのみ存在し、変更時の修正が1か所で済む
6.4 補足:注文明細IDを主キーとする理由

本設計では order_detail_id を代理キーとして主キーにしている。(order_id, product_id)の複合主キーでも設計可能だが、代理キーにすると次の利点がある。

明細を1つの値で一意に特定でき、参照や更新が簡単になる
同一注文内で同じ商品を別行として登録する場合にも対応しやすい