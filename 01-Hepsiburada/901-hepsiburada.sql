/*1

SELECT 
      kategori,
      alt_kategori,
      avg(toplam_tutar) as avg_basket,
      avg(urun_puani) as likes


FROM `project-e914deb5-c2b8-4758-846.sheets.hepsiburada`

group by kategori,alt_kategori

order by kategori,avg_basket desc

*/
--------------------------------------
/*2
select 
      case when urun_puani in(1,2) then 'Düşük Puan'
            when urun_puani in(3,4,5) then 'Yüksek Puan'
            else 'Null'
      end as group1,
      countif(siparis_durumu='Iade Edildi')/count(*) as ret_rate

from `project-e914deb5-c2b8-4758-846.sheets.hepsiburada`


group by group1

order by ret_rate nulls last 

*/
--------------------------------------
/*3
with aa as 
(
select 
      urun_id,
      kategori,
      case when favori_mi =1  then 1 end as like_purc,

from `project-e914deb5-c2b8-4758-846.sheets.hepsiburada`

where siparis_durumu not in ('Iade Edildi','Iptal Edildi') 

),
bb as 
(
select 
      urun_id,
      kategori,
      case when favori_mi =1  then 1 end as like_not_purc,


from `project-e914deb5-c2b8-4758-846.sheets.hepsiburada`

where siparis_durumu in ('Iade Edildi','Iptal Edildi') 

 
)

select
      aa.kategori,
      sum(aa.like_purc) as like_purc,
      sum(bb.like_not_purc)as like_not_purc,
      sum(aa.like_purc)-sum(bb.like_not_purc) diff_to_not_purc


from aa join bb using(urun_id)

group by kategori

*/
-----------------------------------------------
/*4
with aa as 
(
select 
      musteri_id,
      avg(sayfa_gosterim_sayisi) avg_view,
      countif(siparis_durumu='Teslim Edildi')/count(*) as purc_rate

from `project-e914deb5-c2b8-4758-846.sheets.hepsiburada`

group by musteri_id
),
bb as 
(
select 
      case when aa.avg_view between 20 and 24 then '20-24'
            when aa.avg_view between 15 and 20 then '15-20'
            when aa.avg_view between 10 and 15 then '10-15'
            when aa.avg_view between 5 and 10 then '5-10'
            when aa.avg_view between 0 and 5 then '0-5'
      end as gr_view,
      purc_rate


from aa
)

select 
      gr_view,
      avg(purc_rate) avg_purc

from bb

group by gr_view

order by avg_purc desc
*/
----------------------------------------------
/*5
select
      satici_id,
      avg(urun_puani) as av_like,
      sum(net_gelir) as rev,
      sum(toplam_degerlendirme_sayisi) sum_comment,

from `project-e914deb5-c2b8-4758-846.sheets.hepsiburada`

group by satici_id
*/

----------------------------------------------
/*6
with aa as 
(
select
      satici_id,
      satici_tier,
      date(siparis_tarihi) as siparis_tarihi,
      sum(net_gelir) as rev,
      count(*) as orders
      

from `project-e914deb5-c2b8-4758-846.sheets.hepsiburada`

where satici_tier='Bronze'

group by satici_id,satici_tier,siparis_tarihi

),
bb as
(
select
      satici_id,
      min(date(siparis_tarihi)) as first_date,

from aa

group by satici_id

)

select
      satici_id,
      satici_tier,
      extract(month from siparis_tarihi) as months,
      extract(year from siparis_tarihi) as years,
      sum(rev) as rev,
      sum(orders) as orders,
      

from aa join bb using(satici_id)

where siparis_tarihi >= first_date and siparis_tarihi <= date_add(first_date,interval 6 month)

group by satici_id,satici_tier,months ,years

order by satici_id,satici_tier,years,months 

*/
---------------------------------------------
/*7
with aa as 
(
select

      satici_id,
      round(sum(komisyon_tutari)) as sum_com


from `project-e914deb5-c2b8-4758-846.sheets.hepsiburada`

where siparis_durumu not in ('Iptal Edildi','Iade Edildi')

group by satici_id

),
bb as
(

select
      *,
      rank() over (order by sum_com desc) as ranks,
      100*round(sum(sum_com) over(order by sum_com )/sum(sum_com) over(),5) as sum_com_pct

from aa

)

select 
      case when sum_com_pct <=80 then '%80' 
            else '%20'
      end pareto,
      count(*) as sums

from bb

group by pareto
*/
--------------------------------------
/*8
select
      case when kampanya_adi <> '' then 'campaign'
            else 'organic'
      end as status,
      count(*),

from `project-e914deb5-c2b8-4758-846.sheets.hepsiburada`

group by status
*/
----------------------------------------
/*9
select
      cihaz_tipi,
      coalesce(nullif(kampanya_adi,''),'Organik') as camp,
      round(sum(toplam_tutar)) as rev,
      

from `project-e914deb5-c2b8-4758-846.sheets.hepsiburada`

where siparis_durumu not in ('Iptal Edildi','Iade Edildi')

group by cihaz_tipi,camp

order by rev desc

*/
-------------------------------
/*10
with aa as 
(
select
      tekrar_musteri_mi,
      count(*) as counts,
      sum(toplam_tutar) as rev,
      coalesce(nullif(kampanya_adi,''),'Organik') as kampanya

from `project-e914deb5-c2b8-4758-846.sheets.hepsiburada`

WHERE siparis_durumu = 'Teslim Edildi'

group by tekrar_musteri_mi,kampanya

order by kampanya,tekrar_musteri_mi
)

select

      kampanya,
      tekrar_musteri_mi,
      round(rev/sum(rev) over(partition by kampanya ),2) as sum_rev

from aa

order by kampanya,tekrar_musteri_mi
*/
----------------------------------
/*11
with aa as
(
select
      yas_grubu,
      count(*) as all_counts
      
from `project-e914deb5-c2b8-4758-846.sheets.hepsiburada`

group by yas_grubu
),
bb as
(
select
      yas_grubu,
      coalesce(nullif(kampanya_adi,''),'Organic') as status,
      count(*) camp_counts

from `project-e914deb5-c2b8-4758-846.sheets.hepsiburada`
where siparis_durumu='Teslim Edildi'
group by status,yas_grubu

)

select
      status,
      yas_grubu,
      100*round(camp_counts/all_counts,2) as pen_pct,
      rank() over (partition by status order by camp_counts/all_counts desc ) as ranks
from aa join bb using(yas_grubu)

qualify ranks <=3
*/
-------------------------------------------------------
/*12
select 

      case when kargo_ucreti=0 then 'ucretsiz' 
            when kargo_ucreti<>0 then 'ücretli'
      end as kargo_durumu,
      avg(toplam_tutar) as avg_basket,
      sum(net_gelir) as rev,
      countif(siparis_durumu='Teslim Edildi') as teslim,
      count(*) as all_counts,
      countif(siparis_durumu='Teslim Edildi')/count(*)


from `project-e914deb5-c2b8-4758-846.sheets.hepsiburada`

group by kargo_durumu
*/
------------------------------------------------------
/*13
with aa as 
(
select
      yas_grubu,
      odeme_yontemi,
      count(*) as counts,
      avg(toplam_tutar) as avg_rev,

from `project-e914deb5-c2b8-4758-846.sheets.hepsiburada`

group by yas_grubu,odeme_yontemi
)
select
      yas_grubu,
      odeme_yontemi,
      counts/sum(counts) over(partition by yas_grubu) as pct,

from aa
*/
-------------------------------------------------
/*14
with aa as 
(

select
      date_trunc(date(siparis_tarihi),week) as week,
      sum(komisyon_tutari) as com,
      

from `project-e914deb5-c2b8-4758-846.sheets.hepsiburada`

group by week

order by week
),
bb as
(
select *,
      avg(com) over () as avg_com,
      stddev(com) over () as stddev_com
      
from aa
)

select
      week,
      (com-avg_com)/stddev_com as com_pct,

from bb

*/
------------------------------------------------
/*15
select
      format_date('%A',siparis_tarihi) as days,
      count(*) as counts,
      avg(teslimat_gun_sayisi) as avg_deliver


from `project-e914deb5-c2b8-4758-846.sheets.hepsiburada`

group by days

order by counts desc

*/
-------------------------------------------------
/*16
with aa as
(
select
      kargo_firmasi,
      kategori,
      avg(teslimat_gun_sayisi) as avg_deliver,


from `project-e914deb5-c2b8-4758-846.sheets.hepsiburada`

group by kargo_firmasi,kategori

order by avg_deliver desc
)

select
      kargo_firmasi,
      kategori,
      avg_deliver,
      avg(avg_deliver) over() as avg_all,

from aa

*/
-----------------------------------------------
/*17
select
      date_trunc(date(siparis_tarihi),month) as month,
      countif(siparis_durumu='Teslim Edildi')/count(*) teslim_oran,
      countif(siparis_durumu='Iptal Edildi')/count(*) iptal_oran,
      countif(siparis_durumu='Iade Edildi')/count(*) iade_oran,
     

from `project-e914deb5-c2b8-4758-846.sheets.hepsiburada`

group by month order by month

*/
-------------------------------------------------
/*18
with aa as
(

select
      musteri_id,
      case when count(*)<=1 then '1.grup'
            when count(*)<=3 then '3.grup'
            when count(*)<=5 then '5.grup'
            when count(*)<=7 then '7.grup'
            when count(*)<=10 then '9.grup'
      end as segment,
      sum(toplam_tutar) as rev


from `project-e914deb5-c2b8-4758-846.sheets.hepsiburada`

where siparis_durumu <> 'Iptal Edildi'

group by musteri_id
)

select

      segment,
      avg(rev) as avg_rev,
      count(*) as counts

from aa

group by segment
*/
------------------------------------------------
/*19

select
      distinct musteri_id,
      date(siparis_tarihi),

from `project-e914deb5-c2b8-4758-846.sheets.hepsiburada`
where musteri_id not in (
                  select
                        musteri_id,

                  from `project-e914deb5-c2b8-4758-846.sheets.hepsiburada`

                  where date(siparis_tarihi) >= date_sub('2024-12-30',interval 90 day)
                  group by musteri_id,siparis_tarihi
                  )

*/
--------------------------------------
/*20
with aa as
(
select
      musteri_id,
      siparis_tarihi,
      toplam_tutar,
      extract(year from siparis_tarihi) as year,
      

from `project-e914deb5-c2b8-4758-846.sheets.hepsiburada`


), 
bb as 
(

select
      musteri_id,
      min(extract(year from siparis_tarihi)) as cohort_year,
      sum(toplam_tutar) as sums

from aa

group by musteri_id
),
cc as 
(
select
      musteri_id,
      cohort_year,
      year,
      toplam_tutar,
      aa.year-bb.cohort_year as offset_year

from aa join bb using(musteri_id)
),
dd as 
(
select
      cohort_year,
      cc.offset_year,
      count(distinct musteri_id) as aktif_musteri,
      sum(toplam_tutar) as rev,


from cc
group by cohort_year,offset_year
),
ee as

(
select
      cohort_year,
      count(distinct musteri_id) cohort_musteri
from bb

group by cohort_year

)

select
      cohort_year,
      offset_year,
      dd.aktif_musteri,
      ee.cohort_musteri,
      dd.aktif_musteri/ee.cohort_musteri as retention,
      sum(rev) over (partition by cohort_year order by offset_year rows between unbounded preceding and current row) as cumulative

from dd join ee using(cohort_year)

*/
----------------------------------------------------------------
/*21
select
      kategori,
      sum(net_gelir) rev,
      countif(siparis_durumu not in ('Iade Edildi','Iptal Edildi')) as counts,
      avg(toplam_tutar) as avg_basket,
      avg(urun_puani) as likes


from `project-e914deb5-c2b8-4758-846.sheets.hepsiburada`

where date_trunc(date(siparis_tarihi),month)=date_trunc(date_sub('2024-02-01',interval 1 month),month)

group by kategori
*/
---------------------------------------------------------------
/*22
with aa as
(
select
      kategori,
      count(*) as returnss,
      sum(toplam_tutar) rev

from `project-e914deb5-c2b8-4758-846.sheets.hepsiburada`

where date(siparis_tarihi) >= date_sub('2024-02-01',interval 7 day) and siparis_durumu='Iade Edildi'

group by kategori
),
bb as
(
select 
      kategori,
      sum(toplam_tutar) rev2

from `project-e914deb5-c2b8-4758-846.sheets.hepsiburada` 

where date(siparis_tarihi) >= date_sub('2024-02-01',interval 7 day) 

group by kategori
)

select
      kategori,
      returnss,
      rev/rev2 as return_rate

from bb join aa using(kategori)

*/
-------------------------------------------------------
/*23
with aa as
(
select
      kategori,
      sum(toplam_tutar) as rev,

from `project-e914deb5-c2b8-4758-846.sheets.hepsiburada` 

where date(siparis_tarihi) >= date_sub('2024-01-01',interval 1 quarter) 

group by kategori

),
bb as

(
select 
      kategori,
      sum(toplam_tutar) as rev2

from `project-e914deb5-c2b8-4758-846.sheets.hepsiburada`

group by kategori
)

select
      kategori,
      rev/rev2 as quarter_rate

from bb join aa using(kategori)

order by quarter_rate desc

limit 5

*/
----------------------------------------------------------
/*24
select
      distinct musteri_id,
      kargo_firmasi,
      teslimat_gun_sayisi

from `project-e914deb5-c2b8-4758-846.sheets.hepsiburada`

where siparis_durumu ='Kargoda' and toplam_tutar > 1000

order by teslimat_gun_sayisi desc


*/

---------------------------------------------------------
/*25

with aa as
(
select
      kategori,
      sum(toplam_tutar) as rev,


from `project-e914deb5-c2b8-4758-846.sheets.hepsiburada`

where siparis_durumu not in ('Iptal Edildi','Iade Edildi')

group by kategori
), 

bb as
(

select
      kategori,
      rev/sum(rev) over () as pct 
from aa 

)

select 
      sum(pct*pct )
          
from bb

*/
--------------------------------------
/*26

with aa as
(
select
      musteri_id,
      min(date(siparis_tarihi)) as ilk_siparis,
      array_agg(kampanya_adi order by siparis_tarihi limit 1)[offset(0)] as ilk_kampanya,

from `project-e914deb5-c2b8-4758-846.sheets.hepsiburada`

where siparis_durumu not in ('Iptal Edildi','Iade Edildi')

group by musteri_id

),
bb as
(
select
      coalesce(nullif(ilk_kampanya,''),'Organic') as kampanya,
      count(*) as yeni_musteri,
      avg(net_gelir) as ilk_siparis_ort_gelir,
      sum(net_gelir) as toplam_ilk_gelir,

from aa join `project-e914deb5-c2b8-4758-846.sheets.hepsiburada` ss on aa.musteri_id=ss.musteri_id and date(siparis_tarihi)=date(ilk_siparis)

group by kampanya
)
select
      bb.kampanya,
      bb.yeni_musteri,
      bb.ilk_siparis_ort_gelir,
      bb.toplam_ilk_gelir,
      bb.toplam_ilk_gelir/nullif(bb.yeni_musteri,0) as musteri_basina_ort_gelir

from bb 

order by yeni_musteri desc
*/
---------------------------------------------------
/*27
with aa as 
(
select
      musteri_id,
      kategori,
      min(date(siparis_tarihi)) as first_order_date,

from `project-e914deb5-c2b8-4758-846.sheets.hepsiburada`

group by musteri_id,kategori
)
select
      aa.kategori as kategori_a,
      bb.kategori as kategori_b,
      count(*) as birlikte_satin_alan_musteri

from aa join aa as bb on aa.musteri_id=bb.musteri_id 
                              and aa.kategori < bb.kategori
                              and aa.first_order_date <> bb.first_order_date
                                
where aa.first_order_date >= date_sub(aa.first_order_date,interval 30 day)                               

group by kategori_a,kategori_b

order by birlikte_satin_alan_musteri desc
*/
----------------------------------------
/*28
with aa as
(
select *,

FROM UNNEST
([
      STRUCT('Istanbul' AS sehir, 15840900 AS nufus),
      STRUCT('Ankara',  5782285), STRUCT('Izmir',   4479525),
      STRUCT('Bursa',   3194720), STRUCT('Antalya', 2696249),
      STRUCT('Adana',   2274106), STRUCT('Konya',   2277017),
      STRUCT('Gaziantep',2154051),STRUCT('Sanliurfa',2195257),
      STRUCT('Kocaeli', 2008730), STRUCT('Mersin',  1870469),
      STRUCT('Diyarbakir',1791373),STRUCT('Hatay',  1686043),
      STRUCT('Manisa',  1468894), STRUCT('Kayseri', 1441523)
])
),
bb as 
(
select
      musteri_sehir,
      count(*) as counts,
      sum(net_gelir) as sums,
      avg(net_gelir) as avgs

from `project-e914deb5-c2b8-4758-846.sheets.hepsiburada`

group by musteri_sehir

)

select
      musteri_sehir,
      counts,
      sums,
      avgs,
      1000*counts/nufus as siparis_sayisi_nufus_orani
from bb join aa on aa.sehir=bb.musteri_sehir

order by siparis_sayisi_nufus_orani desc

*/
----------------------------------------------
/*29
SELECT
  yas_grubu,
  ROUND(SUM(CASE WHEN kategori='Elektronik'         THEN net_gelir END),0) AS Elektronik,
  ROUND(SUM(CASE WHEN kategori='Giyim & Aksesuar'   THEN net_gelir END),0) AS Giyim_Aksesuar,
  ROUND(SUM(CASE WHEN kategori='Ev & Yasam'          THEN net_gelir END),0) AS Ev_Yasam,
  ROUND(SUM(CASE WHEN kategori='Kozmetik & Kisisel Bakim'
                              THEN net_gelir END),0) AS Kozmetik,
  ROUND(SUM(CASE WHEN kategori='Spor & Outdoor'      THEN net_gelir END),0) AS Spor_Outdoor,
  ROUND(SUM(CASE WHEN kategori='Anne & Bebek'         THEN net_gelir END),0) AS Anne_Bebek,
  ROUND(SUM(CASE WHEN kategori='Mobilya'              THEN net_gelir END),0) AS Mobilya,
  ROUND(SUM(CASE WHEN kategori='Supermarket'          THEN net_gelir END),0) AS Supermarket,
  ROUND(SUM(net_gelir), 0)                                                    AS toplam_gelir
FROM `project-e914deb5-c2b8-4758-846.sheets.hepsiburada`
WHERE siparis_durumu = 'Teslim Edildi'
GROUP BY yas_grubu
ORDER BY yas_grubu;
*/
--------------------------------------------------------------------------------
/*30
with aa as
(
select
      kategori,
      extract(year from siparis_tarihi) as year,
      count(*) counts,
      sum(net_gelir) as rev,
      avg(urun_puani) as likes,
      countif(siparis_durumu = 'Iade Edildi')/count(*) as returnss,
      count(distinct case when tekrar_musteri_mi=0 then musteri_id end) as news

      

from `project-e914deb5-c2b8-4758-846.sheets.hepsiburada`

where siparis_durumu not in ('Iptal Edildi')

group by kategori,year
),
bb as
(
select
      kategori,
      sum(case when year=2023 then counts end) counts_2023,
      sum(case when year=2024 then counts end) counts_2024,
      sum(case when year=2023 then rev end) rev_2023,
      sum(case when year=2024 then rev end) rev_2024,
      avg(case when year=2023 then likes end) likes_2023,
      avg(case when year=2024 then likes end) likes_2024,
      avg(case when year=2023 then returnss end) returnss_2023,
      avg(case when year=2024 then returnss end) returnss_2024,
      sum(case when year=2023 then news end) news_2023,
      sum(case when year=2024 then news end) news_2024,
from aa

group by kategori
),
cc as
(
select
      *,
      (counts_2024-counts_2023)/counts_2024 as counts_rate,
      (rev_2024-rev_2023)/rev_2024 as rev_rate,
      (likes_2024-likes_2023) as likes_rate,
      (returnss_2024-returnss_2023) as returnss,
      (news_2024-news_2023)/news_2024 as news

from bb
)
select
      kategori,
      round(cc.counts_rate,2) as counts_rate,
      round(cc.rev_rate,2) as rev_rate,
      round(cc.likes_rate,2) as likes_rate,
      round(cc.returnss,2) as returnss_rate,
      round(cc.news,2) as news_rate,
      
      0.35*rev_rate/max(rev_rate) over () +
      0.20*likes_rate/max(likes_rate) over () +
      0.1*returnss/max(returnss) over ()  +
      0.1*news/max(news) over ()  +
      0.25*counts_rate/max(counts_rate) over () as composite_score

from cc

order by composite_score desc

*/

---------------------------------------------------------






























