/*1
SELECT  

      kategori,
      count(siparis_id) as siparis_adedi,
      100*sum(toplam_tutar)/sum(sum(toplam_tutar)) over () as pct_total

FROM `project-e914deb5-c2b8-4758-846.sheets.trendyol`

group by kategori
order by pct_total desc

*/

-----------------------------------------
/*2

select 
      kategori,
      avg(urun_puani) as avg_rate,
      count(case when degerlendirme_var_mi=1 then 1 end) as count_yes,
      count(case when degerlendirme_var_mi=0 then 1 end) as count_no,
      count(case when degerlendirme_var_mi=1 then 1 end)/(count(case when degerlendirme_var_mi=1 then 1 end)+count(case when degerlendirme_var_mi=0 then 1 end)) as pct_yes


from `project-e914deb5-c2b8-4758-846.sheets.trendyol`

where urun_puani is not null

group by kategori

order by pct_yes

*/

------------------------------------------
/*3
select 
     cihaz_tipi,
     count(case when siparis_durumu='Teslim Edildi'then 1 end) as count_ok,
     count(*) as count_total,
     count(case when siparis_durumu='Teslim Edildi'then 1 end)/count(*) as count_pct ,
     avg(net_gelir) as avg_turnover,
     avg(nps_puani) as avg_nps


from `project-e914deb5-c2b8-4758-846.sheets.trendyol`

group by cihaz_tipi

*/
--------------------------------------------
/*4
select
      case 
            when indirim_orani_pct<10 then '0-10%'
            when indirim_orani_pct<30 then '10-30%'
            when indirim_orani_pct<50 then '30-50%'
            when indirim_orani_pct<70 then '50-60%'
            else '60%+'
      end as disc_group,

      avg(urun_puani) as av_rate,
      sum(net_gelir) as total_turnover

from `project-e914deb5-c2b8-4758-846.sheets.trendyol`

where siparis_durumu = 'Teslim Edildi'

group by disc_group
*/
--------------------------------------------
/*5
select     
      satici_tier,
      sum(net_gelir) -sum(komisyon_tutari) as total_rev,
      avg(net_gelir-komisyon_tutari) as avg_rev,
      avg(urun_puani) as avg_rate,
      count(*) as total_orders,
      countif(lower(siparis_durumu) like'%iade%')/count(*) as return_pct,
      sum(net_gelir-komisyon_tutari)/sum(sum(net_gelir-komisyon_tutari)) over () as rev_pct

from `project-e914deb5-c2b8-4758-846.sheets.trendyol`

group by satici_tier

*/
--------------------------------------------
/*6
select
      satici_id,
      sum(net_gelir) as sum_revenue,
      100*sum(toplam_tutar)/sum(sum(toplam_tutar)) over () as pct_revenue,
      sum(komisyon_tutari) as sum_commision

from `project-e914deb5-c2b8-4758-846.sheets.trendyol` 

where siparis_durumu = 'Teslim Edildi'

group by satici_id

order by sum_revenue desc

limit 10

*/
--------------------------------------------
/*7

with aa as 
(
select 
      satici_tier,
      format_date('%y %m', siparis_tarihi) as year_month,
      sum(net_gelir) as sum_revenue,
      
from `project-e914deb5-c2b8-4758-846.sheets.trendyol`

group by 1,2
order by 1,2
)

select *,
        lag(sum_revenue) over (partition by satici_tier order by year_month) ,
        100*(sum_revenue/lag(sum_revenue) over (partition by satici_tier order by year_month) -1) as pct     
from aa


*/

---------------------------------------------
/*8
with aa as
(
select
      coalesce(nullif(trim(kampanya_adi),''),'Organik') as kampanya_adi,--***
      count(*) as total_orders,
      avg(toplam_tutar) as cart_value,
      

       
from `project-e914deb5-c2b8-4758-846.sheets.trendyol` where siparis_durumu = 'Teslim Edildi'

group by kampanya_adi
), 
bb as 
(
select *,
      (select aa.cart_value as organic_cart_value 
      from aa 
      where kampanya_adi = 'Organik') as organic_avg

from aa 
)

select *,
       round(1-round(cart_value/organic_avg,4),2)

from bb
*/

-----------------------------------------
/*9

with aa as 
(
select
      kampanya_adi,
      toplam_tutar,
      siparis_tarihi,
      --time(siparis_tarihi) as hours

from `project-e914deb5-c2b8-4758-846.sheets.trendyol`

where kampanya_adi = 'Flash Sale'
)

select
      extract(HOUR FROM siparis_tarihi) as hours,
      
      count(*) as count_order,
      round(sum(toplam_tutar),2) as sum_cart_value
      
 
from aa

group by hours --time_group

order by hours --time_group


*/
---------------------------------
/*10

select
      coalesce(nullif(kampanya_adi,''),'Organik') as kampanya_adi2,
      sum(toplam_tutar-indirimli_fiyat) as sum_disc_value,
      sum(komisyon_tutari) as sum_comm,
      sum(komisyon_tutari)/sum(toplam_tutar-indirimli_fiyat) as ROI,
      


from `project-e914deb5-c2b8-4758-846.sheets.trendyol`

where siparis_durumu = 'Teslim Edildi'

group by kampanya_adi2

order by ROI desc
*/
----------------------------------
/*11
with aa as 
(
select 
      coalesce(nullif(kampanya_adi,''),'Organik') as kampanya_adi,yas_grubu,cinsiyet,
      count(*) as count_order,
      round(avg(toplam_tutar),2) as avg_cart_value,
      round(sum(toplam_tutar),2) as sum_cart_value


from `project-e914deb5-c2b8-4758-846.sheets.trendyol`

where siparis_durumu = 'Teslim Edildi'

group by kampanya_adi,yas_grubu,cinsiyet

order by kampanya_adi,yas_grubu,cinsiyet
)

select *,
       dense_rank() over (partition by kampanya_adi order by sum_cart_value desc ) as ranks,

from aa
qualify dense_rank() over (partition by kampanya_adi order by sum_cart_value desc ) <= 5 --***
*/

----------------------------------
/*12

select
      odeme_yontemi,
      sum(net_gelir) as sum_rev,
      count(*) as counts,
      100*round(sum(net_gelir)/sum(sum(net_gelir)) over (),2) as pct

from `project-e914deb5-c2b8-4758-846.sheets.trendyol`

where siparis_durumu = 'Teslim Edildi'
  
group by odeme_yontemi

*/
-----------------------------------
/*13

select
      taksit_sayisi,
      avg(toplam_tutar) as avg_cart_value,
      countif(siparis_durumu='Iptal Edildi')/count(*) as abort_count_pct,
      countif(siparis_durumu='Iade Edildi')/count(*) as return_count_pct

from `project-e914deb5-c2b8-4758-846.sheets.trendyol`


group by taksit_sayisi

*/

-------------------------------------
/*14

with aa as 
(
select
      format_date('%Y %m',siparis_tarihi) as year_month,
      extract(YEAR FROM siparis_tarihi) as year,
      sum(komisyon_tutari) as total_comm,


from `project-e914deb5-c2b8-4758-846.sheets.trendyol`

group by year_month,year

order by year_month
),
bb as 
(
select *,
       sum(total_comm) over(partition by year order by year_month) as cum

from aa

)
select year_month,year,total_comm,
       lag(total_comm,12) over (order by year) prev_month,
       round(100*(total_comm/lag(total_comm,12) over (order by year)-1),2) as month_pct,
       cum,
       lag(cum,12) over (order by year) prev_cum,
       round(100*(cum/lag(cum,12) over (order by year)-1),2) cum_pct

from bb

*/
--------------------------------------------------
/*15
with aa as 
(
select
      kargo_firmasi,
      teslimat_gun_sayisi,
      avg(teslimat_gun_sayisi) over (partition by kargo_firmasi) as avg_del,

from `project-e914deb5-c2b8-4758-846.sheets.trendyol`

where siparis_durumu='Teslim Edildi'
)

select
      avg(avg_del) as avg_del,
      count(*) as count_del,
      countif(teslimat_gun_sayisi>avg_del),
      countif(teslimat_gun_sayisi>avg_del)/count(*)
from aa

group by kargo_firmasi

*/
------------------------------------------------
/*16
with aa as 
(
select
      musteri_sehir,
      teslimat_gun_sayisi,
      avg(teslimat_gun_sayisi) over (partition by musteri_sehir) as avg_del,
      avg(teslimat_gun_sayisi) over () as avg_del2
      
from `project-e914deb5-c2b8-4758-846.sheets.trendyol`

where siparis_durumu='Teslim Edildi' and teslimat_gun_sayisi>0
)
select
      musteri_sehir,
      avg(avg_del) as avg_del,
      avg(avg_del2) avg_all,
      avg(avg_del)/avg(avg_del2)


from aa

group by musteri_sehir
*/

/* burası şhir ortalamalarının ortalamasını alır,yukardaki ise tüm satırların ortalamasını alır ve daha güvenilir sonuç. 
with aa as
(
select

      musteri_sehir,
      avg(teslimat_gun_sayisi) as avg_del

from `project-e914deb5-c2b8-4758-846.sheets.trendyol`
where siparis_durumu = 'Teslim Edildi' and teslimat_gun_sayisi>0

group by musteri_sehir
)
select *,
      avg(avg_del) over (),
      avg_del/avg(avg_del) over ()
from aa

*/

--------------------------------------------------------------
/*17
with aa as 

(
select
      kategori,
      satici_tier,
      countif(siparis_durumu='Iade Edildi') as ret_count,
      countif(siparis_durumu='Iade Edildi')/count(*) as ret_rate

from `project-e914deb5-c2b8-4758-846.sheets.trendyol`

where siparis_durumu in ('Iade Edildi','Teslim Edildi')

group by kategori,satici_tier

order by 1 ,3 desc
)

select *,
       dense_rank() over (partition by kategori order by ret_rate) as ranks

from aa

qualify ranks =1

*/
------------------------------------------------------------
/*18
select 
      
      case when tekrar_musteri_mi=1 then 'Return' else 'New'
      end as new_return,
      sum(toplam_tutar) as rev,
      avg(oturum_suresi_sn) as avg_duration,
      sum(oturum_suresi_sn) as sum_duration,
      sum(sayfa_gosterim_sayisi) as page_view,
      sum(toplam_degerlendirme_sayisi) as sum_comment




from  `project-e914deb5-c2b8-4758-846.sheets.trendyol`

group by new_return

*/

-------------------------------------------------------------
/*119
select
      case when nps_puani<=6 then 'Detractor'
            when nps_puani<=8 then 'Passive'
            when nps_puani<=10 then 'Promoter'
      end as NPS,
      sum(komisyon_tutari) as rev,
      countif(favori_mi=1) as count_fav,
      countif(cinsiyet='Erkek') as count_male,
      countif(cinsiyet='Kadin') as count_female,
      countif(cinsiyet='Belirtilmemis') as count_unkn,
      sum(oturum_suresi_sn) as sum_duration,
      sum(sayfa_gosterim_sayisi) as page_view,
      avg(urun_puani) as avg_rate,
      avg(taksit_sayisi) as avg_credit


from `project-e914deb5-c2b8-4758-846.sheets.trendyol`

group by NPS

order by NPS desc
*/
-------------------------------------------------------
/*20
with aa as 

(
select
      musteri_id,
      max(date(siparis_tarihi)) as last_seen,
      count(siparis_tarihi) as frequency,
      sum(toplam_tutar) as monetary

from `project-e914deb5-c2b8-4758-846.sheets.trendyol`

group by musteri_id 

),
 bb as 

(
select *,
      date('2025-01-01') as today

from aa
),
cc as 
(

select *,
      date_diff(today,last_seen,day) as recency
      
from bb
),
dd as 
(

select
      *,
      ntile(5) over (order by recency) as r_score,
      ntile(5) over (order by frequency) as f_score,
      ntile(5) over (order by monetary) as m_score

from cc 

)

select 
      *,
      concat(r_score,f_score,m_score) as rfm_score,
      case when r_score >=4 and f_score >=4  and m_score >=4 then 'VIP'
            when r_score >=4 and f_score >=1  and m_score >=1 then 'Sadık'
            when r_score >=2 and f_score >=1  and m_score >=1 then 'Risk Altında'
            when r_score =1 and f_score >=1  and m_score >=1 then 'Uyuyan'
      end

from dd
*/
--------------------------------------------------
/*21

select
      siparis_durumu,
      count(*),
      countif(siparis_durumu='Iptal Edildi')/count(*) over() cancel_rate,
      format("$%'.2f",sum(komisyon_tutari)) as sum_rev
      

from `project-e914deb5-c2b8-4758-846.sheets.trendyol`

where date(siparis_tarihi)='2024-12-30' 

group by siparis_durumu

*/
--------------------------------------------------
/*22

select
      count(*) cargo,
      kargo_firmasi

from `project-e914deb5-c2b8-4758-846.sheets.trendyol`

where siparis_durumu='Kargoda' and date(siparis_tarihi)>=date_trunc('2024-12-31',week)

group by kargo_firmasi
*/
--------------------------------------------------
/*23
select
      approx_quantiles(toplam_tutar,100) [offset(25)] as P25,
      approx_quantiles(toplam_tutar,100) [offset(50)] as P50,
      approx_quantiles(toplam_tutar,100) [offset(75)] as P75,
      approx_quantiles(toplam_tutar,100) [offset(90)] as P90,
      approx_quantiles(toplam_tutar,100) [offset(99)] as P99     

from `project-e914deb5-c2b8-4758-846.sheets.trendyol`

where siparis_durumu <> 'Iptal Edildi'

*/
--------------------------------------------------
/*24

WITH
  customer_classification AS (
    SELECT
      musteri_id,
      MAX(CASE WHEN favori_mi = 1 THEN 1 ELSE 0 END) AS has_favori_siparis
    FROM `project-e914deb5-c2b8-4758-846.sheets.trendyol`
    GROUP BY musteri_id
  ),
  segmented_orders AS (
    SELECT
      s.*,
      CASE
        WHEN c.has_favori_siparis = 1
          THEN 'Favorilere Ekleyip Sipariş Verenler'
        ELSE 'Diğer Sipariş Verenler'
        END
        AS segment
    FROM `project-e914deb5-c2b8-4758-846.sheets.trendyol` s
    JOIN customer_classification c
      ON s.musteri_id = c.musteri_id
  )
SELECT
  segment,

  -- Müşteri & Sipariş Sayıları
  COUNT(DISTINCT musteri_id) AS musteri_sayisi,
  COUNT(*) AS toplam_siparis_sayisi,
  ROUND(SAFE_DIVIDE(COUNT(*), COUNT(DISTINCT musteri_id)), 2)
    AS musteri_basi_ortalama_siparis,

  -- Sipariş Değeri
  ROUND(AVG(toplam_tutar), 2) AS ortalama_siparis_tutari_tl,
  ROUND(AVG(net_gelir), 2) AS ortalama_net_gelir_tl,
  ROUND(SUM(toplam_tutar), 2) AS toplam_ciro_tl,

  -- Ürün & Adet
  ROUND(AVG(adet), 2) AS ortalama_adet,

  -- Tekrar Müşteri Oranı
  ROUND(AVG(CAST(tekrar_musteri_mi AS FLOAT64)) * 100, 2)
    AS tekrar_musteri_orani_pct,

  -- NPS & Değerlendirme
  ROUND(AVG(nps_puani), 2) AS ortalama_nps,
  ROUND(AVG(CAST(degerlendirme_var_mi AS FLOAT64)) * 100, 2)
    AS degerlendirme_yapan_orani_pct,

  -- Kampanya etkisi
  ROUND(
    AVG(
      CASE
        WHEN kampanya_adi IS NOT NULL AND kampanya_adi NOT IN ('', 'Yoksa Yok')
          THEN 1.0
        ELSE 0.0
        END)
      * 100,
    2)
    AS kampanyadan_gelen_siparis_orani_pct
FROM segmented_orders
GROUP BY segment
ORDER BY segment;

*/
-------------------------------------------------




























