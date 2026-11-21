extends Control




const SCENES: = [
	["SAHNE 1 · Dedenin son sözleri", [
		["anlatici_1", "Anlatıcı (açılış kartı)", "Dedem Hırt Hasan, bu mahallenin son delikanlısıydı."],
		["dede_1", "Dede Hırt Hasan", "Torunum... gel, yaklaş. Vaktim az."],
		["dede_2", "Dede Hırt Hasan", "Bak oğlum... bu Cemil. Kırk yıldır benim adamım. Bundan sonra senin adamın."],
		["cemil_1", "Kara Cemil", "Merak etme Hasan Abi. Torunun bana emanet."],
		["ben_1", "Ben (Kaba Dayı sesi)", "Tamam dede. Cemil Abi başımın üstünde."],
		["dede_3", "Dede Hırt Hasan", "Ocak artık senin. O ocak bizim namusumuz; esnafı koru, racondan şaşma."],
		["dede_4", "Dede Hırt Hasan", "Çakal Necmi'ye bu mahalleyi bırakma... oğlum."],
		["ben_2", "Ben (Kaba Dayı sesi)", "Söz dede. Ocağı da mahalleyi de kimseye bırakmayacağım."],
	]],
	["SAHNE 2 · Cenazeden üç gün sonra", [
		["anlatici_5", "Anlatıcı (ara kart)", "Cenazeden üç gün sonra... Hırt Çay Ocağı."],
		["anlatici_2", "Anlatıcı", "Cemil Abi kırk yıl dedemin yanında çay taşımış, onun adamıymış."],
		["anlatici_3", "Anlatıcı", "Ocağın anahtarını bana uzattı. Artık ocak benim, Cemil Abi de benim adamım."],
		["ben_3", "Ben (Kaba Dayı sesi)", "Artık burası bizim Cemil Abi. Dedemin ocağını çakallara yem etmeyeceğiz."],
		["cemil_2", "Kara Cemil", "Dedenin emaneti başımın üstünde evlat. Bu kapıdan kimse haraç alamaz."],
		["necati_1", "Çaycı Necati", "Çaylar benden abi, Hasan Abi'nin ruhuna!"],
		["ben_4", "Ben (Kaba Dayı sesi)", "Ben mahalleyi bir dolaşayım. Siz ocağa göz kulak olun."],
		["cemil_3", "Kara Cemil", "Sen git evlat. Burası bize emanet."],
	]],
	["SAHNE 3 · Necmi'nin baskını", [
		["anlatici_6", "Anlatıcı (ara kart)", "Aynı gün öğleden sonra. Hırt Çay Ocağı."],
		["necmi_1", "Çakal Necmi", "Cemil! Hırt Hasan öldü. Bu ocak artık bana haraç verecek: haftalık beş bin."],
		["cemil_4", "Kara Cemil", "Bu ocak elli yıldır kimseye haraç vermedi Necmi. Bizden de çıkmaz."],
		["necmi_2", "Çakal Necmi", "Racon değişti Cemil! Hasan Abi toprak oldu, bu mahallenin yeni sahibi benim."],
		["cemil_5", "Kara Cemil", "Hasan Abi'nin torunu var. Sen bu ocağın eşiğinden içeri adım atamazsın."],
		["necmi_3", "Çakal Necmi", "Ödemezseniz bu ocak her gün böyle yanar!"],
		["cemil_6", "Kara Cemil", "Silah mı çekiyorsun bana? Hasan Abi'nin ocağında?"],
		["necmi_5", "Çakal Necmi", "Sıkın!"],
		["cemil_7", "Kara Cemil", "Necati, masanın arkasına!"],
		["necati_2", "Çaycı Necati", "Abi, bunlar delirmiş!"],
		["cemil_8", "Kara Cemil", "Hasan Abi'nin ocağına kurşun sıkılmaz! Ver ateşi Necati!"],
		["necmi_6", "Çakal Necmi", "Çekilin! Binin arabaya!"],
		["necmi_4", "Çakal Necmi", "Hırt Hasan'ın torunu duysun: o ocağı da bu mahalleyi de alacağım. Karşıma çıkan, dedesinin yanına gider!"],
		["ben_5", "Ben (Kaba Dayı sesi)", "Cemil Abi! Necati! İyi misiniz?"],
		["cemil_9", "Kara Cemil", "İyiyiz evlat. Camlar gitti ama ocak yerinde."],
		["ben_6", "Ben (Kaba Dayı sesi)", "Bunun hesabını soracağız Cemil Abi. Çakallara yem olmayacağız."],
		["anlatici_4", "Anlatıcı (kapanış kartı)", "Dedemin ocağı bana emanet. Savaş başladı."],
	]],
	["OYUN İÇİ", [
		["bedri_1", "Kör Bedri", "Hasan'ın torunu... Silah satmam, evlat. Hasan'a söz verdim: 'Torunuma silah satma Bedri, o silahı ben veririm' dedi. Verdi de, biliyorum. Ama mermi lazımsa sandıkta var. Kuralı unutma: kadına, çocuğa, polise doğrultmayacaksın. Ben görmem ama duyarım."],
		["husamettin_1", "Hüsamettin Amca", "Dedenin tabancası. Kırk yıl çekmecede yağlanıp durdu, bir kere bile ateşlenmedi. Yanında üç kutu mermi. Hasan'ın şartı şu, bana kelimesi kelimesine söyletti: 'Kadına, çocuğa, polise, masuma doğrultmayacak. Sözle bitecek işi kurşunla bitirmeyecek. Silah son çaredir.' Söz ver bana."],
		["selim_1", "Drift Selim", "Mahallenin yeni ağası mı? Hah! Burası pist, sokak değil. Bir tur at; benim rekorum seksen saniye. Altına inersen bahsi sen alırsın, inemezsen arabanı bana bırakırsın. Paddock'taki yarış noktasından başla."],
		["kenan_1", "Kurt Kenan", "Kırk yıl bu şehrin doğusunda kurt oldum. Yeni yollar geldi, pist geldi, konser geldi; ben hep oradaydım. Sen de bir gün eskiyeceksin evlat. Yeni yollar hep yeni kurtlar getirir."],
	]],
	["GÖREVLER · Kara Cemil", [
		["cemil_g01", "Kara Cemil", "Geldin mi... Otur şöyle, dedenin masasına. Ben kırk yıl Hasan Abi'nin adamı oldum; son nefesinde \"Ocağı torunuma devret Cemil\" dedi. Al, anahtar artık sende: Hırt Çay Ocağı senin, ben de senin adamınım. Necati çayı demler, hasılatı her gün sana verir. Ama bu ocak dedenin namusu; Necmi buna da göz dikti. Yokuşbaşı'nın Çakalları mahalleye göz dikti. Necmi denen it, bizim sokaklarda adam dolaştırıyor. İşlerini de iki yöneticisi çeviriyor: Kasap Haydar ve Tilki Remzi. Önce onları devireceğiz. Ama ilk iş: eli boş dolaşma. Ara sokaktaki Hırt Rüstem'e git, kendine bir bıçak al."],
		["cemil_g02", "Kara Cemil", "Hah, şimdi adama benzedin. Al şu harçlığı. Ama tek başına bir şey olmazsın. Ocağın tam karşısındaki köşede sanayinin çırakları takılır; yanlarına git, konuş, ekibe al. Bir kere aldın mı, ıslık çaldığında nerede olursan gelirler. En az iki kişi topla."],
		["cemil_g03", "Kara Cemil", "Bıçağı almadan gelme. Rüstem ara sokakta, ana caddenin kenarında takılır."],
		["cemil_g04", "Kara Cemil", "Ekip tamam. Şimdi iş ciddileşiyor. Çakalların parkta bir gözcüsü var, bütün gün bizi gözetliyor. Sessizce hallet; eğil, arkasından yaklaş, bıçağı sapla. Gürültü yaparsan bütün park üstüne çullanır."],
		["cemil_g05", "Kara Cemil", "Gözcü gitti; artık savaş açıldı. Çakallar bizi gördüğü yerde saldıracak. Önce Çarşı: dükkânların olduğu yer Kasap Haydar'ın elinde. Oradaki adamlarını temizle, takviye gelir, onları da temizle. Al şu sopayı, işine yarar. Bu da sağlık çantası; sıkışırsan kullan, ölmeyesin."],
		["cemil_g06", "Kara Cemil", "Gözcü hâlâ parkta. Sessiz ol."],
		["cemil_g07", "Kara Cemil", "Çarşı'yı aldın mı? Almadan gelme."],
		["cemil_g08", "Kara Cemil", "Haydar'ı ambulans kaldırmış! Kaburgaları un ufak. Ölmedi ama bir süre ortalıkta yok. Şimdi git, hastanede başucuna otur. Tilki Remzi'nin nerede yattığını ondan öğren. Yatan adam konuşur."],
		["cemil_g09", "Kara Cemil", "Haydar parkta, Çarşı'yı geri almak için adam topluyor. O kasap satırını iyi sallar; mesafeni koru, arkasındakileri önce indir."],
		["cemil_g10", "Kara Cemil", "Remzi Necmi'nin galerisinde ha... Çakal Yamacı'nda, Necmi'nin malikânesinin dibinde. Tilki boşuna dememişler. Önce bölgeleri alacağız, Remzi'yi yalnız bırakacağız. Park, Doğu Yakası, Güney, Kuzey... En az beş bölge bizim olmalı."],
		["cemil_g11", "Kara Cemil", "Hastaneye git dedim. Sanayi'nin batısında, kocaman ACİL yazıyor."],
		["cemil_g12", "Kara Cemil", "Mahallenin çoğu artık bizim. Remzi, Necmi Oto Galeri'ye kapandı; batı yolunun kuzey ucundaki kapıdan Çakal Yamacı'na geç; galeri malikânenin önünde. Galerinin önünde adamları bekliyor. Git, Tilki'nin kuyruğunu kes."],
		["cemil_g13", "Kara Cemil", "İki yönetici de hastanede! Necmi yalnız kaldı ve Yokuşbaşı'na, kendi mahallesine çekildi. Etrafı duvar, kapıda nöbetçi var; izinsiz kimseyi sokmuyorlar. İçeri girmek için kart lazım. Kartları sarı montlu bir ulak taşıyor, Doğu Yakası'ndan kapıya yürür. Onu yolda indir, kartı al."],
		["cemil_g14", "Kara Cemil", "Remzi hâlâ ayakta. Çakal Yamacı'nda, Necmi Oto Galeri'nin önünde."],
		["cemil_g15", "Kara Cemil", "Kart elinde. Şimdi dinle: içeri misafir gibi gireceksin. Elinde silah olmayacak, arkanda adam olmayacak, polis peşinde olmayacak. Necmi'nin bütün işleri bir deftere yazılı; defter depoda. Defteri al, sessizce çık. Kart işe yaramazsa çöp konteynerlerinin arkasında duvarda bir delik var, çocuklar söyledi."],
		["cemil_g16", "Kara Cemil", "Ulak hâlâ yolda. Kapıya varırsa kartlar içeri girer, başa döneriz."],
		["cemil_g17", "Kara Cemil", "Defterde her şey yazıyor... Ama kötü haber var: Haydar'la Remzi hastaneden çıkmış. Necmi ikisine de silah vermiş, kapının içinde bekliyorlarmış. Artık sopayla, bıçakla olmaz. Ama bu mahallede silah satın alınmaz, evlat; deden buna hiç izin vermedi. Dedenin kırk yıllık arkadaşı Hüsamettin Amca'yı aradım. Deden ona bir emanet bırakmış, 'torunum hazır olunca ver' demiş. Hazırsın. Ofisine geç, otur, bekle; geliyor."],
		["cemil_g18", "Kara Cemil", "Defter nerede? Depo Yokuşbaşı'nın batısında, büyük yolun kenarında."],
		["cemil_g19", "Kara Cemil", "Dedenin tabancası belinde, aferin. Ama kapıya yarım şarjörle gidilmez. Hurdacıya uğra, Kör Bedri'den mermi al; o sandığı Hasan Abi'nin hatırına sana açar. Sonra gel."],
		["cemil_g20", "Kara Cemil", "Silahı belinde taşırken polisin önünden geçme; görürlerse hemen aranırsın. Silah son çare. Şimdi ekibini topla — en az üç kişi — ve kapıyı düşür. Nöbetçiler gidince bariyer kalkar, içeri dalarız."],
		["cemil_g21", "Kara Cemil", "Ofisine geç dedim. Hüsamettin Amca yaşlı adam, yolda; bekle onu. Mermiyi sonra Kör Bedri'den alırsın."],
		["cemil_g22", "Kara Cemil", "Kapı düştü! Ne duruyorsun, Yokuşbaşı'nı temizle!"],
		["cemil_g23", "Kara Cemil", "Kapıda iki nöbetçi var. Ekibi topla, gece git — karanlıkta seni geç görürler."],
		["cemil_g24", "Kara Cemil", "Haydar'la Remzi kıraathanenin önünde, ellerinde silah. Bu sefer kaçamayacaklar. Siperden siper ilerle."],
		["cemil_g25", "Kara Cemil", "Yöneticileri yine hastaneye yolladın! Necmi kıraathanede tek başına. Git, işini bitir."],
		["cemil_g26", "Kara Cemil", "Hâkim... Keyfimiz kaçtı. Bulvar'ın öte yanını bilirsin: Pazaryeri, Kavaklık, Çarşıbaşı, bir de o kapılı Yeşilevler Sitesi. Oralar Bulvar Kartalları'nın. Başları Kartal Rıfat; sitede oturur, eli pompalılı adamlarla gezer. Necmi düşünce bizim mahalleye göz dikmişler. Dün Pazaryeri'nde Pazarcı Hatice'nin tezgâhını dağıtmışlar — teyzemin kızıdır. Git, bir dinle."],
		["cemil_g27", "Kara Cemil", "Pazaryeri, Ev Sokağı'nın güneyindeki büyük meydan. Renkli tenteleri görürsün. Hatice ortadaki sıralardan birinde."],
		["cemil_g28", "Kara Cemil", "Haraççılar hâlâ pazarda mı? Esnafı korumayan hâkimlik yapamaz."],
		["cemil_g29", "Kara Cemil", "Pazaryeri ve Kavaklık. İkisini alırsan Kartallar Bulvar'a sıkışır. Çocukları yanına al, ıslık çal."],
		["cemil_g30", "Kara Cemil", "Kuyumcu Zafer'i tanırım; namuslu adamdır. Kartallar onu soyarsa bütün Çarşıbaşı korkuya kapılır. Yanında ol."],
		["cemil_g31", "Kara Cemil", "Yaşar meydanda, kahvehanenin önünde caka satıyor. Etrafındakilerin biri silahlı. Önce onları, sonra Yaşar'ı."],
		["cemil_g32", "Kara Cemil", "Yaşar hastanede, ikinci yatakta. Yatan adam konuşur, bunu Haydar'dan biliyoruz."],
		["cemil_g33", "Kara Cemil", "Çarşıbaşı'nı al. Bulvar'ın iki yakasındaki dükkânlar bize haraç verince Rıfat'ın kasası boşalır."],
		["cemil_g34", "Kara Cemil", "Site. Duvarlı, bekçili, kapısı tek. Bekçi Nuri bizim adamımız, kapıyı açık bırakır. İçeride silahlı adamlar var; kalabalık git."],
		["cemil_g35", "Kara Cemil", "Rıfat yönetimin önünde, pompalısıyla. Uzaktan uğraşma, saçması yakında öldürür. Siperden siper yaklaş."],
		["cemil_g36", "Kara Cemil", "Bulvar'ın iki yakası da senin, Semtin Hâkimi. Kartal kafeste, Necmi hastanede. Esnaf rahat, çocuklar sana selam duruyor. Ama polis artık bütün semti izliyor, ona göre."],
		["cemil_g37", "Kara Cemil", "Mahalle senin, hâkim. Haraçlar her gece kasana giriyor. Yokuşbaşı'nın çocukları bile sana selam veriyor. Necmi hastanede, kapısında polis; çıkınca doğru cezaevine."],
		["cemil_g38", "Kara Cemil", "Hâkim, otur. Bulvar sakinleşti ama para hiç durmaz, yer değiştirir. Doğu'da, yeni yolların, pistin, konser salonunun olduğu yerde bir çete türedi: Doğu Kurtları. Başlarında Kurt Kenan diye ihtiyar bir kurt var. Rıfat'a borç verenler de onlarmış. Mezat salonundan haraç alıyor, pistte bahis döndürüyor, otoparktan para taşıyorlar. Mezatçı Fikret eski dostumdur; git bir dinle."],
		["cemil_g39", "Kara Cemil", "Kenan kelepçeli, Kurtlar dağıldı. Doğu da senin artık... Ama otur, kötü haber var. Necmi'yi dün cezaevine sevk ederken araç yolda kaza yapmış. Necmi yok. Firar etmiş. Yokuşbaşı'nın çocukları onu bekliyormuş; Komiser Sancak bütün semti arıyor. Necmi geri gelecek, biliyorum. Silahını alacağı tek bir yer var bu semtte: Kör Bedri'ye git. Kimin ne aldığını o bilir."],
		["cemil_g40", "Kara Cemil", "Ne duruyorsun, kapıdalar!"],
		["cemil_g41", "Kara Cemil", "Bak hele... Dedenin masasında şimdi senin ekibin oturuyor. Hasan Abi görseydi... Dinle: Necmi kıraathanede, Yokuşbaşı'nın bütün kalıntısıyla. Kurtların ve Kartalların artıkları da yanında. Önce adamları gelecek, hepsi birden. Onlar düşünce son takviyesini yollar. En sonunda da kendisi. Çocuklardan ikisine Bedri'nin tabancalarını verdim; arkanı kollasınlar. Git, dedenin ocağına sıkılan kurşunun hesabını sor."],
		["cemil_g42", "Kara Cemil", "Tek başına gidersen geri gelmezsin. En az üç kişi topla. Sanayi Köşesi'nin çocukları seni bekliyor."],
		["cemil_g43", "Kara Cemil", "Şehrin Hâkimi... Hasan Abi bu kadarını hayal etmemişti. Ocak da semt de emin ellerde."],
		["cemil_g44", "Kara Cemil", "Necati yine çay demliyor, bak. Kolu sarılı ama kimseye bırakmıyor demliği."],
		["cemil_g45", "Kara Cemil", "Komiser Sancak dün uğradı. Çay içti, bir şey demedi. O da bir şey bu devirde."],
		["cemil_g46", "Kara Cemil", "Ocak ayakta... Ama Necati vuruldu. Omzundan. Ambulans aldı, hastanede. Git yanında ol; bir şey görmüş olabilir."],
	]],
	["GÖREVLER · Kör Bedri", [
		["bedri_g01", "Kör Bedri", "Hurda mı getirdin? Yoksa yolunu mu kaybettin evlat?"],
		["bedri_g02", "Kör Bedri", "Ben hurdacıyım, başka bir şey bilmem. Cemil'e selam söyle."],
		["bedri_g03", "Kör Bedri", "Gözlerim görmez ama ayak sesinden tanırım: sen daha çiçeği burnundasın. Git, işini yap."],
		["bedri_g04", "Kör Bedri", "Al bakalım. Hasan da ilk mermisini benden almıştı, kırk yıl önce. Az kullan, iyi kullan evlat. Şimdi git, Cemil seni bekler."],
		["bedri_g05", "Kör Bedri", "Necmi kaçtı ha... Biliyordum. İki gece önce biri sandığa geldi; ayak sesinden tanıdım, topal biri. Altı tabanca istedi, para peşin. Vermedim; ben silah satmam artık. Güldü, 'başka yerden buluruz, ocağın sahibine selam' dedi. Evlat, ocağa dön. Hemen. Bu gece ocağı basacaklar."],
		["bedri_g06", "Kör Bedri", "Adımların Hasan'ınkine benziyor. Sol ayağına biraz fazla basıyorsun; o da öyle yapardı."],
		["bedri_g07", "Kör Bedri", "Kimseye söyleme evlat. Ben hurdacı doğmadım. Yetmişlerin sonunda Ankara'da, kapısında tabela olmayan bir binada çalışırdım. Teşkilat derler. MİT. Bu semte de onlar yolladı beni: çay ocağının üstündeki odadan bir kaçakçı şebekesini dinliyordum."],
		["bedri_g08", "Kör Bedri", "Bir gece biri bizi sattı. Kapıya tuzak kurmuşlar; kapıyı açan ben oldum. Patlamanın ışığını hâlâ görürüm, gördüğüm son şey o. Beni o odadan sırtında çıkaran adam deden Hırt Hasan'dı. Tanımazdı beni bile. 'Benim sokağımda adam ölmez' dedi, o kadar."],
		["bedri_g09", "Kör Bedri", "Anlatmaz. Hasan'ın ağzı sıkıydı, benimki gibi. Teşkilat bana emekli maaşı, yeni bir isim, bir de bu hurdalığı verdi. Gözlerim gitti ama kulaklarım teşkilatta kaldı. Bu semtte bir telsiz cızırdasa ben duyarım. Ne konuşulduğunu merak edersen gel, sor."],
		["bedri_g10", "Kör Bedri", "Teşkilatta ilk öğrettikleri şey susmaktı. İkincisi dinlemek. Üçüncüsünü öğrenemeden gözlerim gitti."],
		["bedri_g11", "Kör Bedri", "Ankara'da kışlar uzundu evlat. Bütün gece kulaklıkla bir kaçakçının horlamasını dinlerdik. Kahramanlık filmlerdeki gibi değil."],
		["bedri_g12", "Kör Bedri", "Şifre defterimi hâlâ ezbere bilirim. Ama kime söyleyeceğim? Teşkilattakiler emekli, kaçakçılar mezarda."],
		["bedri_g13", "Kör Bedri", "Telsiz cızırdıyor: polis seni arıyor. Kıyafetini sayıyorlar, araba plakasını da. Ara sokaklardan git, üstünü değiştir, bir süre ortalıkta görünme."],
		["bedri_g14", "Kör Bedri", "Çakallar tetikte. Telsizlerinde senin adın geçiyor; seni görürlerse soru sormadan saldırırlar. Fırın arkasıyla parkı gözcüler tutuyor, oradan dolaşma."],
		["bedri_g15", "Kör Bedri", "Kartallar doğuda nöbet değiştiriyor. Adamları seni tanıyor, görür görmez saldırırlar. Nöbet değişiminde, gece yarısı, kapıları on dakika boş kalıyor."],
		["bedri_g16", "Kör Bedri", "Komiser Sancak devriye çizelgesini değiştirmiş: gece ikiyle dört arası Bulvar'da ekip yok."],
		["bedri_g17", "Kör Bedri", "Yokuşbaşı'nda biri kaçak çay getiriyor; Bakkal Ziya'nın arka odası tıka basa."],
		["bedri_g18", "Kör Bedri", "Karakolda telsizler eski; frekansı ben bulurum, onlar beni bulamaz."],
		["bedri_g19", "Kör Bedri", "Necmi'nin adamları ankesörlü telefondan konuşuyor. Eski usul. Ama ben eski usulü bilirim."],
	]],
	["GÖREVLER · Kasap Haydar", [
		["haydar_g01", "Kasap Haydar", "Ahh... Sen misin? Geldin mi bitirmeye? Burada hemşireler var, bağırırım!"],
		["haydar_g02", "Kasap Haydar", "Tamam tamam! Bırak şunu! Çakal Yamacı... Necmi'nin oto galerisi, malikânenin önünde. Remzi orada oturur, arka kapıyı hep açık bırakır. Kaçmak için... Ahh. Necmi bunu duyarsa beni bu yatakta boğar."],
		["haydar_g03", "Kasap Haydar", "...Alay mı ediyorsun? Hıh. Bak, sen delikanlı adamsın, bunu kabul ediyorum. Remzi'ye ben de güvenmem zaten. Çakal Yamacı'ndaki Necmi Oto Galeri. Tilki orada. Ben bir şey söylemedim."],
		["haydar_g04", "Kasap Haydar", "İki kere aynı yatağa düştüm... Yeter. Çıkınca memlekete döneceğim. Satırı da bırakacağım."],
		["haydar_g05", "Kasap Haydar", "Hemşire! Bu adamı dışarı çıkarın!"],
		["haydar_g06", "Kasap Haydar", "Kaburgalarım kaynayınca görüşeceğiz seninle..."],
		["haydar_g07", "Kasap Haydar", "Necmi abi bana çiçek bile yollamadı. Hayırsız."],
		["haydar_g08", "Kasap Haydar", "Şaşırdın mı? Ben de şaşırdım... Memlekete gittim, döndüm. Satırı bıraktım, kasap dükkânında çalışıyorum artık. Necmi geçen hafta beni çağırdı, 'yine yanıma gel' dedi. Gitmedim. Ama kulağım hâlâ sokakta: Bu gece kuyumcuya girecekler, kasayı boşaltıp Necmi'nin kaçış parasını yapacaklar. Sonra da Topal Sedat... Necati'yi o vurdu. Kuzey Yokuşu'nda saklanıyor. Bu borcumu ödesin, sana iki kere yenildim."],
		["haydar_g09", "Kasap Haydar", "Kasap dükkânına uğra, en iyi kıymayı sana ayırırım."],
		["haydar_g10", "Kasap Haydar", "Satırı bıraktım. Bir daha da almam."],
		["haydar_g11", "Kasap Haydar", "Necmi'nin sonu da benim gibi olmasın, olur mu? ...Yok, olsun."],
	]],
	["GÖREVLER · Tilki Remzi", [
		["remzi_g01", "Tilki Remzi", "Tilki bile bazen kapana kısılır. Ama bil ki Necmi'nin altıpatları hep dolu."],
		["remzi_g02", "Tilki Remzi", "Ben aslında hep senin tarafındaydım... Şaka şaka. Git buradan."],
		["remzi_g03", "Tilki Remzi", "Galeriye dokunma, oradaki arabaların hepsi senetli."],
		["remzi_g04", "Tilki Remzi", "Doktor ne zaman çıkarım diyor? Yarın mı?"],
	]],
	["GÖREVLER · Bıçkın Yaşar", [
		["yasar_g01", "Bıçkın Yaşar", "Ne istiyorsun? ...Tamam, tamam, bağırma. Rıfat beni yaktı zaten; ambulansı bile o çağırmadı, esnaf çağırdı. Site'de, B kapısından gir. Yönetim binasında oturur. Pompalısı masanın altında. Gece bekçisi Nuri sizden yana, kapıyı açık bırakır. Ama içeride en az beş adam var, ikisi silahlı."],
		["yasar_g02", "Bıçkın Yaşar", "Kaburgam... Dokunma!"],
		["yasar_g03", "Bıçkın Yaşar", "Rıfat bir kere bile aramadı. Kartal dedikleri, akbabaymış."],
		["yasar_g04", "Bıçkın Yaşar", "Çıkınca Kavaklık'ta simit satacağım, yemin ederim."],
	]],
	["GÖREVLER · Kartal Rıfat", [
		["rifat_g01", "Kartal Rıfat", "Bulvar'ı aldın, siteyi aldın... Ama ben otuz yıl o kapının önünde bekledim. Sen de bekleyeceksin. Herkes bir gün bir kapının önünde bekler, evlat."],
	]],
	["GÖREVLER · Çakal Necmi", [
		["necmi_g01", "Çakal Necmi", "Kelepçeyi gördün mü? Komiser Sancak kapıda bekliyor. ...Mahalle senin oldu. Ama Yokuşbaşı'nın çocukları unutmaz. Bir gün biri de senin yatağının başında böyle duracak."],
		["necmi_g02", "Çakal Necmi", "İki kere... İki kere aynı kıraathanenin önünde yere serildim. Hasan Abi'nin torunu... Dedene benzemişsin. O da beni bir kere dövmüştü, ben on beş yaşındayken. Ocağın önünde. ...Bitti. Mahalle de, semt de, şehir de senin."],
	]],
	["GÖREVLER · Anlatıcı", [
		["anlatici_g01", "Anlatıcı", "Necmi yerde. Ambulans onu hastaneye kaldırdı; kapısında polis bekliyor, iyileşince doğru cezaevine. Çakallar dağıldı. Sokaklar, esnaf, haraç... Hepsi artık senin. Ama Bulvar'ın güneyinde başka bir çete var: Bulvar Kartalları. Kara Cemil seni arıyor."],
		["anlatici_g02", "Anlatıcı", "Kartal Rıfat sitenin önünde yere serildi. Pompalı elinden kayıp gitti; ambulansın arkasından polis arabası geldi. Bulvar Kartalları dağıldı. Pazaryeri'nin teyzeleri, Çarşıbaşı'nın esnafı, Kavaklık'ın gençleri... Bulvar'ın iki yakası artık tek bir adı biliyor. Hırt. Semtin Hâkimi."],
		["anlatici_g03", "Anlatıcı", "Kurt Kenan kontrol kulesinin dibinde yere serildi. Pompalısı pistin asfaltında kaldı. Mezat salonu, pist, otopark, konser meydanı... Doğu Kurtları dağıldı. Ama Kara Cemil seni ocağa çağırıyor. Sesi hiç iyi gelmiyor."],
		["anlatici_g04", "Anlatıcı", "Çakal Necmi ikinci kez kıraathanenin önünde yere serildi. Bu sefer ambulansın önünde iki polis arabası vardı; Komiser Sancak kelepçeyi kendi taktı. Ocakta Necati, kolu sarılı, ilk çayı dedenin masasına koydu. Kara Cemil masanın başında, kırmızı montuyla, hiçbir şey demeden uzun uzun baktı. Mahalle, Bulvar, Doğu... Sokaklar artık tek bir adı biliyor, ama o ad artık haraç değil, söz demek: Hırt. Şehrin Hâkimi."],
		["anlatici_g05", "Anlatıcı", "Depoda Necmi'nin eski defterinin yırtılmış son sayfası duruyor. Üstünde üç kelime: \"PAZARYERİ — CUMA — HEPSİ\". Kartalların artıkları da onunla."],
	]],
	["GÖREVLER · Pazarcı Hatice", [
		["hatice_g01", "Pazarcı Hatice", "Cemil mi yolladı seni? Allah razı olsun... Bak şu domatesler, ezik büzük. Kartallar her hafta haraç istiyor; vermeyince tezgâhı devirdiler. İşte geliyorlar yine! Arkanda, dört kişiler!"],
		["hatice_g02", "Pazarcı Hatice", "Gördün mü nasıl kaçtılar... Pardon, nasıl yere serildiler! Bütün pazar seni konuşuyor. Ama dinle: Kartalların iki büyüğü var. Bıçkın Yaşar Çarşıbaşı'nda kahvehanenin önünde takılır, Kartal Rıfat da Yeşilevler Sitesi'nde, yönetim binasında oturur. Önce Pazaryeri ile Kavaklık'ı al; esnaf sana güvensin."],
		["hatice_g03", "Pazarcı Hatice", "Ne duruyorsun, arkanda!"],
		["hatice_g04", "Pazarcı Hatice", "Domatesler bugün bal gibi! Sana iki kilo ayırdım."],
		["hatice_g05", "Pazarcı Hatice", "Cemil'e söyle, Pazar günü kahvaltıya gelsin."],
		["hatice_g06", "Pazarcı Hatice", "Kartallar artık pazara uğramıyor. Herkes sana dua ediyor."],
		["hatice_g07", "Pazarcı Hatice", "Domates, biber, patlıcaaan! Gel abi gel!"],
		["hatice_g08", "Pazarcı Hatice", "Kartalların haraçından bıktık usandık..."],
		["hatice_g09", "Pazarcı Hatice", "Cemil'in arkadaşı mısın? Selam söyle."],
		["hatice_g10", "Pazarcı Hatice", "Pazaryeri mi yazıyormuş? Ay ben bunu biliyordum, sabahtan beri Kavaklık tarafında yabancı yüzler dolaşıyor... İşte! Geliyorlar! Hem de kalabalık!"],
		["hatice_g11", "Pazarcı Hatice", "İki kere kurtardın bu pazarı, evladım. Bak, sana bir şey söyleyeyim: parkta biri seni soruyordu. Kocaman bir adam, eli satır tutmuş gibi duruyor ama gözleri yumuşamış. 'Hırt'ın torununa söyle, parkta bekliyorum' dedi."],
	]],
	["GÖREVLER · Kuyumcu Zafer", [
		["zafer_g01", "Kuyumcu Zafer", "Kapıyı kapatayım, kimse duymasın... Kartallar dün akşam geldi. 'Ya haraç, ya bu gece dükkân bizim' dediler. Polise gitsem Rıfat'ın adamı var orada. Bu gece, 21'den sonra gelirler. Dükkânın önünde olursan... hayatım boyu unutmam."],
		["zafer_g02", "Kuyumcu Zafer", "Sen olmasan şimdi vitrinler boştu, ben de yerde yatıyordum. Bu dükkânda sana her zaman indirim var, %20. Bir de şunu bil: Kartalların sağ kolu Bıçkın Yaşar her akşam kahvehanenin önünde oturur. Onu devirirsen Rıfat yalnız kalır."],
	]],
	["GÖREVLER · Mezatçı Fikret", [
		["fikret_g01", "Mezatçı Fikret", "Cemil'in çocuğu musun? Gel, gel... Otuz yıldır bu mezatta tokmak sallarım. Kurtlar geldi geleli her satıştan yüzde yirmi alıyorlar. Vermeyince salonun camını indirdiler. İşte yine geldiler, kapının önündeler! Dört kişiler!"],
		["fikret_g02", "Mezatçı Fikret", "Allah senden razı olsun. Dinle: Kurtların asıl parası mezattan değil, pistten. Drift Selim diye bir velet var, Kenan'ın yeğeni. Paddock'ta bahis döndürüyor; kim yarışırsa onun arabası kazanıyor, para Kenan'a gidiyor. Onu kendi oyununda yenersen bütün Doğu gülmekten kırılır. Al şu harçlığı, benzinin olsun."],
		["fikret_g03", "Mezatçı Fikret", "Kapının önündeler! Ne duruyorsun!"],
		["fikret_g04", "Mezatçı Fikret", "Bugünkü mezatta eski bir Murat 131 var, kaçırma."],
		["fikret_g05", "Mezatçı Fikret", "Kurtlar gitti, salon yine dolu. Sağ ol evlat."],
		["fikret_g06", "Mezatçı Fikret", "Tokmak elimde oldukça bu salonda haraç yok."],
	]],
	["GÖREVLER · Drift Selim", [
		["selim_g01", "Drift Selim", "Hile yaptın! Pistin kenarını kestin, gördüm! ...Bana bak, Kenan dayım bunu duyarsa beni pistin ortasına gömer. Ya paranı geri verirsin ya da... Çocuklar! Gelin buraya!"],
		["selim_g02", "Drift Selim", "Ne bakıyorsun?"],
		["selim_g03", "Drift Selim", "Tamam abi, tamam! Ben sadece yarışırım, gerisini dayım bilir. Bahis paraları her gece otoparkın çatısında toplanıyor; Kenan'ın adamları çantayı orada el değiştiriyor, sonra mezattan aklanıyor. Bu gece de olacak. Çatı katı, en üst. ...Dayıma ben söyledim deme."],
		["selim_g04", "Drift Selim", "Arabam... arabam nerede?"],
		["selim_g05", "Drift Selim", "Bir dahaki yarışta görüşürüz."],
		["selim_g06", "Drift Selim", "Hemşire, telefonumu verir misiniz?"],
	]],
	["GÖREVLER · Sessiz Harun", [
		["harun_g01", "Sessiz Harun", "...Kenan beni bıraktı. Ambulansı Fikret çağırdı, biliyor musun? Mezatçı. Hıh. Kenan pistin kontrol kulesinin dibinde. Bütün adamları orada, ikisi silahlı. Kaçmaya hazırlanıyor. Git."],
	]],
	["GÖREVLER · Çaycı Necati", [
		["necati_g01", "Çaycı Necati", "Abi... Ocak nasıl? Demlik? Ben iyiyim, omzumdan sıyırdı. Yüzünü gördüm: Topal Sedat'tı, Necmi'nin eski şoförü. Giderken bağırdılar: 'Depoda toplanıyoruz, Necmi abi gelince hepsini yakacağız' diye. Yokuşbaşı'ndaki eski depo abi. Git ama dikkat et."],
		["necati_g02", "Çaycı Necati", "Demliği kimseye verme abi, ben gelince alırım."],
		["necati_g03", "Çaycı Necati", "Hemşire hanım çay bilmiyor, söyleyin şuna."],
		["necati_g04", "Çaycı Necati", "Omzum iyi, yarın çıkarım."],
	]],
	["GÖREVLER · Topal Sedat", [
		["sedat_g01", "Topal Sedat", "Beni vursan da Necmi abiyi bulamazsın... Ah! Tamam! Kıraathane. Yokuşbaşı Kıraathanesi, yine aynı yer. 'Hırt'ın torunu oraya gelmeye cesaret edemez' diyor. Bütün Yokuşbaşı orada, Kartalların, Kurtların artıkları da. Kaç silahlı var bilmiyorum. Çok."],
		["sedat_g02", "Topal Sedat", "Bacağım zaten topaldı, şimdi iki oldu..."],
		["sedat_g03", "Topal Sedat", "Necmi abi gelecek, görürsün."],
		["sedat_g04", "Topal Sedat", "Beni polise vermeyin..."],
	]],
	["GÖREVLER · Hüsamettin Amca", [
		["husamettin_g01", "Hüsamettin Amca", "Otur evlat, otur, kalkma... Şu odaya bak. Atatürk'ün resmi, bayrak, Hasan'ın masası... Deden görse gözleri dolardı. Biz onunla bu mahallede kırk yıl çay içtik; ben saatçiydim, o ocakçı. Akşamları tam bu sandalyede tavla oynardık."],
		["husamettin_g02", "Hüsamettin Amca", "Hasan kavgayı sevmezdi ama kavgadan da kaçmazdı. Necmi on beş yaşındayken ocağın önünde bir çırağa el kaldırmıştı; Hasan onu kulağından tutup mahalleden çıkardı. Ölmeden üç ay önce bana bu paketi verdi. 'Hüsamettin,' dedi, 'torunum bir gün bu ocağı korumak zorunda kalırsa, Cemil hazır derse, bunu ona ver. Silah satın alıp eline silah alan adam olmasın; dedesinin emaneti olsun.' Cemil dün aradı. 'Hazır' dedi."],
		["husamettin_g03", "Hüsamettin Amca", "Aferin. Mermi biterse Kör Bedri'ye git; o silah satmaz artık, Hasan'a söz verdi, ama mermisi olur. Hadi, Cemil seni bekliyor. Allah'a emanet ol evlat."],
		["husamettin_g04", "Hüsamettin Amca", "Yine ben geldim evlat... Necmi'yle son hesaba gidiyormuşsun, Cemil söyledi. Hasan'ın bir emaneti daha vardı. 'İş büyürse, torunum bütün mahalleyi arkasına alıp bir kapıya yürürse, bunu da ver' demişti. Hiç vermek istemezdim."],
		["husamettin_g05", "Hüsamettin Amca", "Bir makineli. Akrep derler. Hasan bunu bir kere bile eline almadı; 'Allah göstermesin' der dururdu. Yanında mermisi. Şart aynı: kadına, çocuğa, polise, masuma yok. Bir de... Sağ dön evlat. Hasan'ın torununu da toprağa vermeyeyim, ben bu yaşta."],
		["husamettin_g06", "Hüsamettin Amca", "Hasan'la bu masada kırk yıl tavla oynadık. Hep o yenerdi, hileci."],
		["husamettin_g07", "Hüsamettin Amca", "Saatçi dükkânını kapattım ama saatler hâlâ kafamda tıkırdıyor."],
		["husamettin_g08", "Hüsamettin Amca", "Bayrağı düzgün asmışsın, aferin. Hasan da her sabah bakardı ona."],
	]],
	["GÖREVLER · Organizasyon Şefi Selin", [
		["selin_g01", "Organizasyon Şefi Selin", "Kapı temiz, seyirci içeride, kimse kimseye pay vermiyor. Bunu unutmayacağım. Al, bu kart VIP odasına açılıyor; bu gece de, ondan sonraki gecelerde de."],
		["selin_g02", "Organizasyon Şefi Selin", "Meydandalar! Seyirciyi içeri aldık, ama kapıyı kırarlarsa..."],
		["selin_g03", "Organizasyon Şefi Selin", "Sen Cemil Abi'nin söylediği kişisin, değil mi? Kurtlar bu gece kapıdan pay istiyor: bilet başına on lira. Vermezsek salonu basacaklarmış. Meydanda toplanıyorlar şu an. Güvenlik ekibim iyi ama kavga için değil, kontrol için."],
	]],
	["GÖREVLER · Kara Cemil (emanet araba)", [
		["cemil_g47", "Kara Cemil", "Bir de şu anahtarı al. Bu benim arabam, kırk yıllık Şahan'ım; ocağın yanında park hâlinde duruyor. Sana emanet, bir yere sürterse kulağını çekerim. Bıçağı alınca doğru buraya."],
	]],
	["CAMİ · İmam Efendi (ezan, kamet, Fâtiha ve sûreler)", [
		["imam_ezan", "İmam Efendi (ezan: öğle, ikindi, akşam, yatsı)", "[slow, melodic call to prayer] اللَّهُ أَكْبَرُ اللَّهُ أَكْبَرُ، اللَّهُ أَكْبَرُ اللَّهُ أَكْبَرُ. أَشْهَدُ أَنْ لَا إِلَٰهَ إِلَّا اللَّهُ، أَشْهَدُ أَنْ لَا إِلَٰهَ إِلَّا اللَّهُ. أَشْهَدُ أَنَّ مُحَمَّدًا رَسُولُ اللَّهِ، أَشْهَدُ أَنَّ مُحَمَّدًا رَسُولُ اللَّهِ. حَيَّ عَلَى الصَّلَاةِ، حَيَّ عَلَى الصَّلَاةِ. حَيَّ عَلَى الْفَلَاحِ، حَيَّ عَلَى الْفَلَاحِ. اللَّهُ أَكْبَرُ اللَّهُ أَكْبَرُ. لَا إِلَٰهَ إِلَّا اللَّهُ."],
		["imam_ezan_sabah", "İmam Efendi (sabah ezanı)", "[slow, melodic call to prayer] اللَّهُ أَكْبَرُ اللَّهُ أَكْبَرُ، اللَّهُ أَكْبَرُ اللَّهُ أَكْبَرُ. أَشْهَدُ أَنْ لَا إِلَٰهَ إِلَّا اللَّهُ، أَشْهَدُ أَنْ لَا إِلَٰهَ إِلَّا اللَّهُ. أَشْهَدُ أَنَّ مُحَمَّدًا رَسُولُ اللَّهِ، أَشْهَدُ أَنَّ مُحَمَّدًا رَسُولُ اللَّهِ. حَيَّ عَلَى الصَّلَاةِ، حَيَّ عَلَى الصَّلَاةِ. حَيَّ عَلَى الْفَلَاحِ، حَيَّ عَلَى الْفَلَاحِ. الصَّلَاةُ خَيْرٌ مِنَ النَّوْمِ، الصَّلَاةُ خَيْرٌ مِنَ النَّوْمِ. اللَّهُ أَكْبَرُ اللَّهُ أَكْبَرُ. لَا إِلَٰهَ إِلَّا اللَّهُ."],
		["imam_kamet", "İmam Efendi (kamet)", "اللَّهُ أَكْبَرُ اللَّهُ أَكْبَرُ، اللَّهُ أَكْبَرُ اللَّهُ أَكْبَرُ. أَشْهَدُ أَنْ لَا إِلَٰهَ إِلَّا اللَّهُ، أَشْهَدُ أَنْ لَا إِلَٰهَ إِلَّا اللَّهُ. أَشْهَدُ أَنَّ مُحَمَّدًا رَسُولُ اللَّهِ، أَشْهَدُ أَنَّ مُحَمَّدًا رَسُولُ اللَّهِ. حَيَّ عَلَى الصَّلَاةِ، حَيَّ عَلَى الصَّلَاةِ. حَيَّ عَلَى الْفَلَاحِ، حَيَّ عَلَى الْفَلَاحِ. قَدْ قَامَتِ الصَّلَاةُ، قَدْ قَامَتِ الصَّلَاةُ. اللَّهُ أَكْبَرُ اللَّهُ أَكْبَرُ. لَا إِلَٰهَ إِلَّا اللَّهُ."],
		["imam_tekbir", "İmam Efendi", "اللَّهُ أَكْبَرُ"],
		["imam_semiallah", "İmam Efendi", "سَمِعَ اللَّهُ لِمَنْ حَمِدَهُ"],
		["imam_selam", "İmam Efendi", "السَّلَامُ عَلَيْكُمْ وَرَحْمَةُ اللَّهِ"],
		["imam_dua", "İmam Efendi", "اللَّهُمَّ أَنْتَ السَّلَامُ وَمِنْكَ السَّلَامُ، تَبَارَكْتَ يَا ذَا الْجَلَالِ وَالْإِكْرَامِ"],
		["imam_subhaneke", "İmam Efendi (Sübhâneke)", "سُبْحَانَكَ اللَّهُمَّ وَبِحَمْدِكَ. وَتَبَارَكَ اسْمُكَ. وَتَعَالَى جَدُّكَ. وَجَلَّ ثَنَاؤُكَ. وَلَا إِلَهَ غَيْرُكَ."],
		["imam_fatiha", "İmam Efendi (Fâtiha)", "بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ. الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ. الرَّحْمَٰنِ الرَّحِيمِ. مَالِكِ يَوْمِ الدِّينِ. إِيَّاكَ نَعْبُدُ وَإِيَّاكَ نَسْتَعِينُ. اهْدِنَا الصِّرَاطَ الْمُسْتَقِيمَ. صِرَاطَ الَّذِينَ أَنْعَمْتَ عَلَيْهِمْ غَيْرِ الْمَغْضُوبِ عَلَيْهِمْ وَلَا الضَّالِّينَ."],
		["imam_sure_ihlas", "İmam Efendi (İhlâs)", "قُلْ هُوَ اللَّهُ أَحَدٌ. اللَّهُ الصَّمَدُ. لَمْ يَلِدْ وَلَمْ يُولَدْ. وَلَمْ يَكُن لَّهُ كُفُوًا أَحَدٌ."],
		["imam_sure_kevser", "İmam Efendi (Kevser)", "إِنَّا أَعْطَيْنَاكَ الْكَوْثَرَ. فَصَلِّ لِرَبِّكَ وَانْحَرْ. إِنَّ شَانِئَكَ هُوَ الْأَبْتَرُ."],
		["imam_sure_asr", "İmam Efendi (Asr)", "وَالْعَصْرِ. إِنَّ الْإِنسَانَ لَفِي خُسْرٍ. إِلَّا الَّذِينَ آمَنُوا وَعَمِلُوا الصَّالِحَاتِ وَتَوَاصَوْا بِالْحَقِّ وَتَوَاصَوْا بِالصَّبْرِ."],
		["imam_sure_felak", "İmam Efendi (Felak)", "قُلْ أَعُوذُ بِرَبِّ الْفَلَقِ. مِن شَرِّ مَا خَلَقَ. وَمِن شَرِّ غَاسِقٍ إِذَا وَقَبَ. وَمِن شَرِّ النَّفَّاثَاتِ فِي الْعُقَدِ. وَمِن شَرِّ حَاسِدٍ إِذَا حَسَدَ."],
		["imam_sure_nas", "İmam Efendi (Nâs)", "قُلْ أَعُوذُ بِرَبِّ النَّاسِ. مَلِكِ النَّاسِ. إِلَٰهِ النَّاسِ. مِن شَرِّ الْوَسْوَاسِ الْخَنَّاسِ. الَّذِي يُوَسْوِسُ فِي صُدُورِ النَّاسِ. مِنَ الْجِنَّةِ وَالنَّاسِ."],
		["imam_sure_kureys", "İmam Efendi (Kureyş)", "لِإِيلَافِ قُرَيْشٍ. إِيلَافِهِمْ رِحْلَةَ الشِّتَاءِ وَالصَّيْفِ. فَلْيَعْبُدُوا رَبَّ هَٰذَا الْبَيْتِ. الَّذِي أَطْعَمَهُم مِّن جُوعٍ وَآمَنَهُم مِّنْ خَوْفٍ."],
		["imam_sure_duha", "İmam Efendi (Duhâ)", "وَالضُّحَىٰ. وَاللَّيْلِ إِذَا سَجَىٰ. مَا وَدَّعَكَ رَبُّكَ وَمَا قَلَىٰ. وَلَلْآخِرَةُ خَيْرٌ لَّكَ مِنَ الْأُولَىٰ. وَلَسَوْفَ يُعْطِيكَ رَبُّكَ فَتَرْضَىٰ. أَلَمْ يَجِدْكَ يَتِيمًا فَآوَىٰ. وَوَجَدَكَ ضَالًّا فَهَدَىٰ. وَوَجَدَكَ عَائِلًا فَأَغْنَىٰ. فَأَمَّا الْيَتِيمَ فَلَا تَقْهَرْ. وَأَمَّا السَّائِلَ فَلَا تَنْهَرْ. وَأَمَّا بِنِعْمَةِ رَبِّكَ فَحَدِّثْ."],
		["imam_sure_insirah", "İmam Efendi (İnşirâh)", "أَلَمْ نَشْرَحْ لَكَ صَدْرَكَ. وَوَضَعْنَا عَنكَ وِزْرَكَ. الَّذِي أَنقَضَ ظَهْرَكَ. وَرَفَعْنَا لَكَ ذِكْرَكَ. فَإِنَّ مَعَ الْعُسْرِ يُسْرًا. إِنَّ مَعَ الْعُسْرِ يُسْرًا. فَإِذَا فَرَغْتَ فَانصَبْ. وَإِلَىٰ رَبِّكَ فَارْغَبْ."],
		["imam_sure_tin", "İmam Efendi (Tîn)", "وَالتِّينِ وَالزَّيْتُونِ. وَطُورِ سِينِينَ. وَهَٰذَا الْبَلَدِ الْأَمِينِ. لَقَدْ خَلَقْنَا الْإِنسَانَ فِي أَحْسَنِ تَقْوِيمٍ. ثُمَّ رَدَدْنَاهُ أَسْفَلَ سَافِلِينَ. إِلَّا الَّذِينَ آمَنُوا وَعَمِلُوا الصَّالِحَاتِ فَلَهُمْ أَجْرٌ غَيْرُ مَمْنُونٍ. فَمَا يُكَذِّبُكَ بَعْدُ بِالدِّينِ. أَلَيْسَ اللَّهُ بِأَحْكَمِ الْحَاكِمِينَ."],
		["imam_sure_zilzal", "İmam Efendi (Zilzâl)", "إِذَا زُلْزِلَتِ الْأَرْضُ زِلْزَالَهَا. وَأَخْرَجَتِ الْأَرْضُ أَثْقَالَهَا. وَقَالَ الْإِنسَانُ مَا لَهَا. يَوْمَئِذٍ تُحَدِّثُ أَخْبَارَهَا. بِأَنَّ رَبَّكَ أَوْحَىٰ لَهَا. يَوْمَئِذٍ يَصْدُرُ النَّاسُ أَشْتَاتًا لِّيُرَوْا أَعْمَالَهُمْ. فَمَن يَعْمَلْ مِثْقَالَ ذَرَّةٍ خَيْرًا يَرَهُ. وَمَن يَعْمَلْ مِثْقَالَ ذَرَّةٍ شَرًّا يَرَهُ."],
		["imam_sure_adiyat", "İmam Efendi (Âdiyât)", "وَالْعَادِيَاتِ ضَبْحًا. فَالْمُورِيَاتِ قَدْحًا. فَالْمُغِيرَاتِ صُبْحًا. فَأَثَرْنَ بِهِ نَقْعًا. فَوَسَطْنَ بِهِ جَمْعًا. إِنَّ الْإِنسَانَ لِرَبِّهِ لَكَنُودٌ. وَإِنَّهُ عَلَىٰ ذَٰلِكَ لَشَهِيدٌ. وَإِنَّهُ لِحُبِّ الْخَيْرِ لَشَدِيدٌ. أَفَلَا يَعْلَمُ إِذَا بُعْثِرَ مَا فِي الْقُبُورِ. وَحُصِّلَ مَا فِي الصُّدُورِ. إِنَّ رَبَّهُم بِهِمْ يَوْمَئِذٍ لَّخَبِيرٌ."],
		["imam_sure_karia", "İmam Efendi (Kâria)", "الْقَارِعَةُ. مَا الْقَارِعَةُ. وَمَا أَدْرَاكَ مَا الْقَارِعَةُ. يَوْمَ يَكُونُ النَّاسُ كَالْفَرَاشِ الْمَبْثُوثِ. وَتَكُونُ الْجِبَالُ كَالْعِهْنِ الْمَنفُوشِ. فَأَمَّا مَن ثَقُلَتْ مَوَازِينُهُ. فَهُوَ فِي عِيشَةٍ رَّاضِيَةٍ. وَأَمَّا مَنْ خَفَّتْ مَوَازِينُهُ. فَأُمُّهُ هَاوِيَةٌ. وَمَا أَدْرَاكَ مَا هِيَهْ. نَارٌ حَامِيَةٌ."],
		["imam_sure_fil", "İmam Efendi (Fîl)", "أَلَمْ تَرَ كَيْفَ فَعَلَ رَبُّكَ بِأَصْحَابِ الْفِيلِ. أَلَمْ يَجْعَلْ كَيْدَهُمْ فِي تَضْلِيلٍ. وَأَرْسَلَ عَلَيْهِمْ طَيْرًا أَبَابِيلَ. تَرْمِيهِم بِحِجَارَةٍ مِّن سِجِّيلٍ. فَجَعَلَهُمْ كَعَصْفٍ مَّأْكُولٍ."],
		["imam_sure_nasr", "İmam Efendi (Nasr)", "إِذَا جَاءَ نَصْرُ اللَّهِ وَالْفَتْحُ. وَرَأَيْتَ النَّاسَ يَدْخُلُونَ فِي دِينِ اللَّهِ أَفْوَاجًا. فَسَبِّحْ بِحَمْدِ رَبِّكَ وَاسْتَغْفِرْهُ إِنَّهُ كَانَ تَوَّابًا."],
		["imam_hosgeldin", "İmam Efendi", "Hoş geldin evladım."],
		["imam_buyur", "İmam Efendi", "Selamün aleyküm, buyur evlat."],
		["imam_allahin_evi", "İmam Efendi", "Allah'ın evine hoş geldin."],
		["imam_saflar", "İmam Efendi", "Saflar sıklaşsın, omuz omuza."],
		["imam_kabul", "İmam Efendi", "Allah kabul etsin evladım."],
		["imam_kabul_cemaat", "İmam Efendi", "Allah kabul etsin."],
		["imam_yar", "İmam Efendi", "Allah yar ve yardımcın olsun."],
	]],
]

const EXTS: = ["mp3", "ogg", "wav"]
const GOLD: = Color(1.0, 0.78, 0.25)

var _list: VBoxContainer
var _status: Label
var _count: Label
var _dialog: FileDialog
var _dir_dialog: FileDialog
var _player: AudioStreamPlayer
var _pick_id: = ""
var _playing_path: = ""
var el: Eleven
var _el_btn: Button
var _overlay: Control
var _gen_bytes: = PackedByteArray()

static func voice_dir() -> String:
	var d: = OS.get_data_dir().path_join("HIRT").path_join("seslendirme")
	DirAccess.make_dir_recursive_absolute(d)
	return d

func _ready() -> void:
	get_window().title = "HIRT Ses Stüdyosu v3"
	get_window().min_size = Vector2i(960, 600)
	var bg: = ColorRect.new()
	bg.color = Color(0.05, 0.05, 0.06)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var outer: = MarginContainer.new()
	outer.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		outer.add_theme_constant_override("margin_" + side, 28 if side in ["left", "right"] else 18)
	add_child(outer)
	var v: = VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	outer.add_child(v)
	var head: = HBoxContainer.new()
	head.add_theme_constant_override("separation", 8)
	v.add_child(head)
	var t: = Label.new()
	t.text = "HIRT · SES STÜDYOSU"
	t.add_theme_font_size_override("font_size", 34)
	t.add_theme_color_override("font_color", GOLD)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(t)
	el = Eleven.new()
	add_child(el)
	el.status.connect(func(t): _status.text = t)
	el.connected.connect(func(_ok):
		_update_el_btn()
		if is_instance_valid(_settings_save_btn) and _settings_pending.is_empty() and _overlay != null:
			_open_settings())
	_el_btn = _btn("ElevenLabs: bağlı değil", _open_settings, Color(0.25, 0.12, 0.35))
	head.add_child(_el_btn)
	head.add_child(_btn("✎ Serbest metin", func(): _open_gen("", "anlatici", ""), Color(0.12, 0.25, 0.3)))
	head.add_child(_btn("+ Ses oluştur", _open_design, Color(0.35, 0.18, 0.08)))
	head.add_child(_btn("◎ Anlatıcı + Ben birlikte oku", func(): _confirm_together(["anlatici", "ben"], "anlatici"), Color(0.1, 0.3, 0.25)))
	head.add_child(_btn("Eski klasörden içe aktar", _import_pick, Color(0.15, 0.22, 0.35)))
	head.add_child(_btn("Klasörü aç", func(): OS.shell_open(voice_dir())))
	var info: = Label.new()
	info.text = "Her repliğin yanındaki \"Dosya seç\"e bas, o repliğin sesini seç. Dosyanın adı önemli değil. Sesler sabit bir klasöre kaydedilir; oyunun yeni sürümlerini indirsen de kaybolmaz. Oyun açıkken atama yaptıysan oyunu yeniden başlat."
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.add_theme_font_size_override("font_size", 15)
	info.add_theme_color_override("font_color", Color(0.82, 0.82, 0.88))
	v.add_child(info)
	var sh: = HBoxContainer.new()
	v.add_child(sh)
	_count = Label.new()
	_count.add_theme_font_size_override("font_size", 16)
	_count.add_theme_color_override("font_color", GOLD)
	sh.add_child(_count)
	_missing_btn = _btn("♪ Eksik sesleri üret", _gen_missing, Color(0.3, 0.12, 0.38))
	sh.add_child(_missing_btn)
	_status = Label.new()
	_status.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_status.add_theme_font_size_override("font_size", 16)
	_status.add_theme_color_override("font_color", Color(0.6, 1.0, 0.65))
	_status.clip_text = true
	sh.add_child(_status)
	var sc: = ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(sc)
	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", 5)
	sc.add_child(_list)
	_player = AudioStreamPlayer.new()
	_player.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_player)
	head.add_child(_btn("■ Durdur", func():
		_player.stop()
		_status.text = "Durduruldu.", Color(0.3, 0.12, 0.12)))
	_dialog = FileDialog.new()
	_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	_dialog.access = FileDialog.ACCESS_FILESYSTEM
	_dialog.use_native_dialog = true
	_dialog.filters = PackedStringArray(["*.mp3, *.ogg, *.wav ; Ses dosyaları"])
	_dialog.title = "Ses dosyasını seç"
	_dialog.file_selected.connect(_on_file)
	add_child(_dialog)
	_dir_dialog = FileDialog.new()
	_dir_dialog.file_mode = FileDialog.FILE_MODE_OPEN_DIR
	_dir_dialog.access = FileDialog.ACCESS_FILESYSTEM
	_dir_dialog.use_native_dialog = true
	_dir_dialog.title = "Eski \"seslendirme\" klasörünü seç"
	_dir_dialog.dir_selected.connect(_import_dir)
	add_child(_dir_dialog)
	get_window().files_dropped.connect(_on_drop)
	_rebuild()
	if el.api_key != "":
		el.connect_account(el.api_key)
	_process_download_list()
	if AudioServer.get_driver_name() == "Dummy":
		_status.text = "Uyarı: ses sürücüsü açılamadı; hoparlör/kulaklık bağlı mı?"

func _btn(text: String, cb: Callable, col: Color = Color(0.2, 0.2, 0.24)) -> Button:
	var b: = Button.new()
	b.text = text
	b.add_theme_font_size_override("font_size", 15)
	b.custom_minimum_size = Vector2(0, 32)
	var sb: = StyleBoxFlat.new()
	sb.bg_color = col
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	b.add_theme_stylebox_override("normal", sb)
	var shv: = sb.duplicate()
	shv.bg_color = col.lightened(0.2)
	b.add_theme_stylebox_override("hover", shv)
	b.add_theme_stylebox_override("pressed", shv)
	b.add_theme_stylebox_override("focus", shv)
	b.pressed.connect(cb)
	return b

static func current_file(id: String) -> String:
	for ext in EXTS:
		var p: = voice_dir().path_join("%s.%s" % [id, ext])
		if FileAccess.file_exists(p):
			var fa: = FileAccess.open(p, FileAccess.READ)
			if fa != null and fa.get_length() >= 2048:
				return p
	return ""

func _rebuild() -> void:
	for c in _list.get_children():
		c.queue_free()
	var total: = 0
	var have: = 0
	for scn in SCENES:
		var h: = Label.new()
		h.text = str(scn[0])
		h.add_theme_font_size_override("font_size", 21)
		h.add_theme_color_override("font_color", GOLD)
		_list.add_child(h)
		for L in scn[1]:
			total += 1
			var id: String = L[0]
			var cur: = current_file(id)
			if cur != "":
				have += 1
			var row: = PanelContainer.new()
			var rs: = StyleBoxFlat.new()
			rs.bg_color = Color(0.1, 0.11, 0.13) if cur == "" else Color(0.08, 0.16, 0.1)
			rs.set_corner_radius_all(6)
			rs.content_margin_left = 10
			rs.content_margin_right = 8
			rs.content_margin_top = 5
			rs.content_margin_bottom = 5
			row.add_theme_stylebox_override("panel", rs)
			_list.add_child(row)
			var hb: = HBoxContainer.new()
			hb.add_theme_constant_override("separation", 8)
			row.add_child(hb)
			var mark: = Label.new()
			mark.text = "✔" if cur != "" else "✖"
			mark.add_theme_font_size_override("font_size", 20)
			mark.add_theme_color_override("font_color", Color(0.4, 1, 0.5) if cur != "" else Color(1, 0.4, 0.35))
			mark.custom_minimum_size = Vector2(24, 0)
			hb.add_child(mark)
			var tv: = VBoxContainer.new()
			tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			hb.add_child(tv)
			var who: = Label.new()
			who.text = "%s   ·   %s" % [L[1], id]
			who.add_theme_font_size_override("font_size", 13)
			who.add_theme_color_override("font_color", Color(1, 0.85, 0.55))
			tv.add_child(who)
			var tx: = Label.new()
			tx.text = "\"%s\"" % L[2]
			tx.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			tx.add_theme_font_size_override("font_size", 16)
			tv.add_child(tx)
			if cur != "":
				var st: AudioStream = _load(cur)
				var fl: = Label.new()
				fl.text = "Kayıtlı: %s%s" % [cur.get_file(), ("  (%.1f sn)" % st.get_length()) if st != null else ""]
				fl.add_theme_font_size_override("font_size", 12)
				fl.add_theme_color_override("font_color", Color(0.6, 0.9, 0.65))
				tv.add_child(fl)
				hb.add_child(_btn("▶ Dinle", func(): _play(cur), Color(0.15, 0.3, 0.2)))
			hb.add_child(_btn("♪ Üret", func(): _open_gen(id, _spk(id), str(L[2])), Color(0.3, 0.12, 0.38)))
			hb.add_child(_btn("Dosya seç…", func(): _pick(id), Color(0.35, 0.25, 0.08)))
			if cur != "":
				hb.add_child(_btn("Kaldır", func(): _remove(id), Color(0.35, 0.1, 0.1)))
	_count.text = "Seslendirilen: %d / %d" % [have, total]
	if is_instance_valid(_missing_btn):
		var miss: = _missing_lines()
		var chars: = 0
		for L in miss:
			chars += str(L[2]).length()
		_missing_btn.visible = not miss.is_empty()
		_missing_btn.text = "♪ Eksik %d sesi üret (≈%d kredi)" % [miss.size(), chars]


var _missing_btn: Button
func _missing_lines() -> Array:
	var out: Array = []
	for scn in SCENES:
		for L in scn[1]:
			if current_file(str(L[0])) == "":
				out.append(L)
	return out

var _gen_failed: Array = []
func _gen_missing() -> void:
	_gen_failed.clear()
	if el.api_key == "":
		_status.text = "Önce ElevenLabs'e bağlan (API anahtarı)."
		_open_settings()
		return
	_regen_queue = _missing_lines()
	_gen_missing_next(_regen_queue.size(), 0)

func _gen_missing_next(total: int, done: int) -> void:
	if _regen_queue.is_empty():
		_status.text = "%d eksik ses üretildi ✔  Oyunu yeniden başlatınca duyulur." % done
		if not _gen_failed.is_empty():
			_status.text += "  Üretilemeyen: " + ", ".join(_gen_failed)
		_rebuild()
		_update_el_btn()
		return
	var L: Array = _regen_queue.pop_front()
	var id: String = L[0]
	var sp: = _spk(id)
	_status.text = "Eksik sesler üretiliyor: %d / %d (%s)" % [done + 1, total, id]
	el.generate(str(L[2]), el.voice_for(sp), el.model_for(sp), el.settings_for(sp), func(ok: bool, data: PackedByteArray, err: String):
		if ok:
			var tmp: = OS.get_user_data_dir().path_join("uretim_%s.mp3" % id)
			var f: = FileAccess.open(tmp, FileAccess.WRITE)
			f.store_buffer(data)
			f.close()
			_assign(id, tmp)
			_gen_missing_next(total, done + 1)
		else:

			_gen_failed.append("%s (%s)" % [id, err.left(90)])
			_gen_missing_next(total, done))

func _pick(id: String) -> void:
	_pick_id = id
	var dl: = OS.get_system_dir(OS.SYSTEM_DIR_DOWNLOADS)
	if dl != "":
		_dialog.current_dir = dl
	_dialog.popup_centered_ratio(0.7)

func _assign(id: String, path: String) -> bool:
	var ext: = path.get_extension().to_lower()
	if not ext in EXTS:
		_status.text = "Bu dosya türü desteklenmiyor (mp3, ogg ya da wav seç)."
		return false
	var fa: = FileAccess.open(path, FileAccess.READ)
	if fa == null or fa.get_length() < 2048:
		_status.text = "Seçilen dosya boş ya da okunamadı."
		return false
	fa.close()
	var dst: = voice_dir().path_join("%s.%s" % [id, ext])
	if path.simplify_path() == dst.simplify_path():
		return true
	var tmp: = dst + ".yeni"
	if DirAccess.copy_absolute(path, tmp) != OK:
		_status.text = "Kopyalanamadı: " + path.get_file()
		return false
	for e in EXTS:
		var old: = voice_dir().path_join("%s.%s" % [id, e])
		if FileAccess.file_exists(old):
			DirAccess.remove_absolute(old)
	DirAccess.rename_absolute(tmp, dst)
	return true

func _on_file(path: String) -> void:
	if _pick_id == "":
		return
	if _assign(_pick_id, path):
		_status.text = "%s  →  %s kaydedildi." % [path.get_file(), _pick_id]
		_play(current_file(_pick_id))
	_pick_id = ""
	_rebuild()

func _on_drop(files: PackedStringArray) -> void:
	if _pick_id != "" and files.size() > 0:
		_on_file(files[0])

func _remove(id: String) -> void:
	for e in EXTS:
		var p: = voice_dir().path_join("%s.%s" % [id, e])
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(p)
	_status.text = "%s kaldırıldı; oyunda yazıyla gösterilecek." % id
	_rebuild()

func _import_pick() -> void:
	_dir_dialog.popup_centered_ratio(0.7)

func _import_dir(dir: String) -> void:
	var n: = 0
	for scn in SCENES:
		for L in scn[1]:
			for ext in EXTS:
				var p: = dir.path_join("%s.%s" % [L[0], ext])
				if FileAccess.file_exists(p) and _assign(L[0], p):
					n += 1
					break
	_status.text = "%d ses içe aktarıldı." % n
	_rebuild()

func _load(path: String) -> AudioStream:
	match path.get_extension().to_lower():
		"mp3": return AudioStreamMP3.load_from_file(path)
		"ogg": return AudioStreamOggVorbis.load_from_file(path)
		"wav": return AudioStreamWAV.load_from_file(path)
	return null

func _play(path: String) -> void:
	if path == "":
		return
	var s: = _load(path)
	if s == null:
		_status.text = "Ses okunamadı: " + path.get_file()
		return
	_player.stop()
	_player.stream = s
	_player.volume_db = 3.0
	_player.play()
	_playing_path = path
	_status.text = "Çalıyor: %s" % path.get_file()

func _process(_d: float) -> void:
	if _player and _player.playing and _player.stream:
		_status.text = "▶ Çalıyor: %s   %.1f / %.1f sn   (ses cihazı: %s)" % [_playing_path.get_file(), _player.get_playback_position(), _player.stream.get_length(), AudioServer.output_device]



func _update_el_btn() -> void:
	if el.linked:
		_el_btn.text = "ElevenLabs ✔  (%s kredi)" % (str(el.chars_left) if el.chars_left >= 0 else "?")
	else:
		_el_btn.text = "ElevenLabs: bağlı değil"

func _close_overlay() -> void:
	if _overlay and is_instance_valid(_overlay):
		_overlay.queue_free()
	_overlay = null

func _make_overlay(title: String, w: float = 760.0) -> VBoxContainer:
	_close_overlay()
	_overlay = Control.new()
	_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_overlay)
	var dim: = ColorRect.new()
	dim.color = Color(0, 0, 0, 0.6)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay.add_child(dim)
	var cc: = CenterContainer.new()
	cc.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay.add_child(cc)
	var pc: = PanelContainer.new()
	var sb: = StyleBoxFlat.new()
	sb.bg_color = Color(0.09, 0.09, 0.11)
	sb.border_color = GOLD
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(10)
	sb.set_content_margin_all(18)
	pc.add_theme_stylebox_override("panel", sb)
	pc.custom_minimum_size = Vector2(w, 0)
	cc.add_child(pc)
	var v: = VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	pc.add_child(v)
	var hb: = HBoxContainer.new()
	v.add_child(hb)
	var t: = Label.new()
	t.text = title
	t.add_theme_font_size_override("font_size", 24)
	t.add_theme_color_override("font_color", GOLD)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hb.add_child(t)
	hb.add_child(_btn("✕", _close_overlay))
	return v

func _lbl(parent: Node, text: String, size: int = 15, col: Color = Color(0.85, 0.85, 0.9)) -> Label:
	var l: = Label.new()
	l.text = text
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	parent.add_child(l)
	return l

func _voice_option(sel_id: String) -> OptionButton:
	var ob: = OptionButton.new()
	ob.add_theme_font_size_override("font_size", 15)
	var ch: = el.voice_choices()
	var found: = false
	for i in ch.size():
		ob.add_item(str(ch[i][0]))
		ob.set_item_metadata(i, ch[i][1])
		if ch[i][1] == sel_id:
			ob.select(i)
			found = true
	if not found:
		if sel_id != "":
			ob.add_item("Özel ses: " + sel_id)
			ob.set_item_metadata(ob.item_count - 1, sel_id)
			ob.select(ob.item_count - 1)
		else:
			ob.add_item("— ses seç —")
			ob.set_item_metadata(ob.item_count - 1, "")
			ob.select(ob.item_count - 1)
	return ob

func _model_option(sel: String) -> OptionButton:
	var ob: = OptionButton.new()
	ob.add_theme_font_size_override("font_size", 15)
	var ms: = el.model_choices()
	for i in ms.size():
		ob.add_item(str(ms[i][1]))
		ob.set_item_metadata(i, ms[i][0])
		if ms[i][0] == sel:
			ob.select(i)
	return ob

const SPEAKER_NAMES: = { "anlatici": "Anlatıcı (spiker sesi)", "kd": "Anlatıcı 2 ve 3 (Kaba Dayı)", "dede": "Dede Hırt Hasan", "cemil": "Kara Cemil", "necmi": "Çakal Necmi", "necati": "Çaycı Necati", "ben": "Ben (Kaba Dayı sesi)", "bedri": "Kör Bedri", "husamettin": "Hüsamettin Amca", "selim": "Drift Selim", "kenan": "Kurt Kenan", "imam": "İmam Efendi" }

func _open_settings() -> void:
	var v: = _make_overlay("ElevenLabs bağlantısı", 820)
	_lbl(v, "Google ile giriş: ElevenLabs, başka uygulamaların Google hesabınla giriş yapmasına izin vermiyor. Onun yerine elevenlabs.io'ya Google hesabınla gir, Ayarlar → API Keys'ten bir anahtar oluştur ve buraya yapıştır. Anahtar yalnızca bu bilgisayarda şifreli saklanır.", 14)
	var hb: = HBoxContainer.new()
	v.add_child(hb)
	var key: = LineEdit.new()
	key.secret = true
	key.placeholder_text = "sk_... ElevenLabs API anahtarı"
	key.text = el.api_key
	key.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	key.add_theme_font_size_override("font_size", 15)
	hb.add_child(key)
	hb.add_child(_btn("Göster", func(): key.secret = not key.secret))
	var hb2: = HBoxContainer.new()
	v.add_child(hb2)
	hb2.add_child(_btn("Google ile ElevenLabs'e gir / anahtar al", func(): OS.shell_open("https://elevenlabs.io/app/settings/api-keys"), Color(0.15, 0.22, 0.35)))
	hb2.add_child(_btn("Bağlan ve kaydet", func(): el.connect_account(key.text), Color(0.15, 0.35, 0.2)))
	var st: = _lbl(v, "Durum: " + (("bağlı ✔ — kalan kredi %s" % (str(el.chars_left) if el.chars_left >= 0 else "?")) if el.linked else "bağlı değil"), 15, Color(0.6, 1, 0.65))
	el.status.connect(func(t): if is_instance_valid(st): st.text = "Durum: " + t)
	_lbl(v, "Karakterlerin sesleri: değiştir, sonra \"✔ Kaydet\"e bas. (Hesabındaki kendi seslerin de listede; görünmüyorsa \"Sesleri yenile\".)", 16, GOLD)
	var grid: = GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 12)
	v.add_child(grid)
	var pending: = { }
	var save_btn: Button
	var mark_labels: = { }
	for sp in SPEAKER_NAMES:
		var l: = Label.new()
		l.text = SPEAKER_NAMES[sp]
		l.add_theme_font_size_override("font_size", 15)
		grid.add_child(l)
		var ob: = _voice_option(el.voice_for(sp))
		ob.custom_minimum_size = Vector2(420, 0)
		grid.add_child(ob)
		var cell: = HBoxContainer.new()
		grid.add_child(cell)
		cell.add_child(_btn("Ayarlar", func(): _open_voice_settings(sp), Color(0.2, 0.22, 0.3)))
		var mk: = Label.new()
		mk.custom_minimum_size = Vector2(120, 0)
		mk.add_theme_font_size_override("font_size", 13)
		cell.add_child(mk)
		mark_labels[sp] = mk
		ob.item_selected.connect(func(i):
			var vid: String = ob.get_item_metadata(i)
			if vid == el.voice_for(sp):
				pending.erase(sp)
				mk.text = ""
			else:
				pending[sp] = vid
				mk.text = "● kaydedilmedi"
				mk.add_theme_color_override("font_color", Color(1, 0.75, 0.3))
			if is_instance_valid(_settings_save_btn):
				_settings_save_btn.disabled = pending.is_empty()
				_settings_save_btn.text = ("✔ Kaydet (%d değişiklik)" % pending.size()) if not pending.is_empty() else "✔ Kaydet")
	var regen_box: = VBoxContainer.new()
	_settings_regen_box = regen_box
	_settings_pending = pending
	_settings_marks = mark_labels
	var hbid: = HBoxContainer.new()
	v.add_child(hbid)
	var spo: = _speaker_option(false)
	hbid.add_child(spo)
	var idle: = LineEdit.new()
	idle.placeholder_text = "ElevenLabs ses ID'si yapıştır (ör. 6otQIgz9ndZeRUV1PwDM)"
	idle.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hbid.add_child(idle)
	hbid.add_child(_btn("ID'yi ata", func():
		var sp2: String = spo.get_item_metadata(spo.selected)
		if idle.text.strip_edges() != "" and sp2 != "":
			el.speaker_voice[sp2] = idle.text.strip_edges()
			el.save_cfg()
			_open_settings()
			_status.text = "%s için ses ID'si kaydedildi." % SPEAKER_NAMES.get(sp2, sp2)))
	var hb3: = HBoxContainer.new()
	v.add_child(hb3)
	save_btn = _btn("✔ Kaydet", func(): _save_voice_changes(), Color(0.15, 0.35, 0.2))
	save_btn.disabled = true
	_settings_save_btn = save_btn
	hb3.add_child(save_btn)
	hb3.add_child(_btn("Sesleri yenile", func():
		if el.api_key != "":
			el.connect_account(el.api_key)
		_open_settings()))
	hb3.add_child(_btn("Kapat", _close_overlay))
	v.add_child(regen_box)

var _settings_regen_box: VBoxContainer
var _settings_pending: Dictionary = { }
var _settings_marks: Dictionary = { }
var _settings_save_btn: Button

func _save_voice_changes() -> void:
	var changed: Array = _settings_pending.keys()
	for sp in changed:
		el.speaker_voice[sp] = _settings_pending[sp]
		if is_instance_valid(_settings_marks.get(sp)):
			_settings_marks[sp].text = "✔ kaydedildi"
			_settings_marks[sp].add_theme_color_override("font_color", Color(0.5, 1, 0.6))
	_settings_pending.clear()
	el.save_cfg()
	if is_instance_valid(_settings_save_btn):
		_settings_save_btn.disabled = true
		_settings_save_btn.text = "✔ Kaydet"
	_status.text = "Ses seçimleri kaydedildi ✔ (%s)" % ", ".join(changed.map(func(x): return SPEAKER_NAMES.get(x, x)))

	if is_instance_valid(_settings_regen_box):
		for c in _settings_regen_box.get_children():
			c.queue_free()
		for sp in changed:
			var ids: = _lines_of(sp)
			if ids.is_empty():
				continue
			var chars: = 0
			for L in ids:
				chars += str(L[2]).length()
			var row: = HBoxContainer.new()
			_settings_regen_box.add_child(row)
			var lb: = Label.new()
			lb.text = "%s: kayıtlı %d replik hâlâ eski sesle." % [SPEAKER_NAMES.get(sp, sp), ids.size()]
			lb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			row.add_child(lb)
			row.add_child(_btn("Hepsini yeni sesle üret (≈%d kredi)" % chars, func(): _regen_speaker(sp), Color(0.3, 0.12, 0.38)))

## v3: yalnızca anlatıcı 2 ve 3 Kaba Dayı sesiyle (ayrı rol); diğer bütün anlatıcılar spiker sesiyle
const KD_ANLATICI: = ["anlatici_2", "anlatici_3"]
func _spk(id: String) -> String:
	if id in KD_ANLATICI:
		return "kd"
	return id.get_slice("_", 0)

func _lines_of(sp: String) -> Array:
	var out: Array = []
	for scn in SCENES:
		for L in scn[1]:
			if _spk(str(L[0])) == sp:
				out.append(L)
	return out

var _regen_queue: Array = []
func _regen_speaker(sp: String) -> void:
	if el.api_key == "":
		_status.text = "Önce ElevenLabs'e bağlan (API anahtarı)."
		return
	_regen_queue = _lines_of(sp)
	_close_overlay()
	_regen_next(sp, _regen_queue.size(), 0)

func _regen_next(sp: String, total: int, done: int) -> void:
	if _regen_queue.is_empty():
		_status.text = "%s: %d replik yeni sesle üretildi ✔" % [SPEAKER_NAMES.get(sp, sp), done]
		_rebuild()
		_update_el_btn()
		return
	var L: Array = _regen_queue.pop_front()
	var id: String = L[0]
	_status.text = "%s yeni sesle üretiliyor: %d / %d (%s)" % [SPEAKER_NAMES.get(sp, sp), done + 1, total, id]
	el.generate(str(L[2]), el.voice_for(sp), el.model_for(sp), el.settings_for(sp), func(ok: bool, data: PackedByteArray, err: String):
		if ok:
			var tmp: = OS.get_user_data_dir().path_join("uretim_%s.mp3" % id)
			var f: = FileAccess.open(tmp, FileAccess.WRITE)
			f.store_buffer(data)
			f.close()
			_assign(id, tmp)
			_regen_next(sp, total, done + 1)
		else:

			_gen_failed.append("%s (%s)" % [id, err.left(90)])
			_gen_missing_next(total, done))

func _open_gen(id: String, sp: String, text: String) -> void:
	var title: = ("♪ %s · %s" % [SPEAKER_NAMES.get(sp, sp), id]) if id != "" else "✎ Serbest metin"
	var v: = _make_overlay(title, 860)
	if not el.linked:
		_lbl(v, "Önce üstteki \"ElevenLabs\" düğmesinden bağlan.", 15, Color(1, 0.6, 0.5))
	_lbl(v, "Metin (duygu etiketi ekleyebilirsin, ör. [shouting], [whispering], [sad] — v3 modelinde çalışır):", 14)
	var te: = TextEdit.new()
	te.text = text
	te.custom_minimum_size = Vector2(0, 110)
	te.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	te.add_theme_font_size_override("font_size", 17)
	v.add_child(te)
	var cnt: = _lbl(v, "", 13, Color(0.7, 0.7, 0.75))
	var upd: = func(): cnt.text = "%d karakter ≈ %d kredi" % [te.text.length(), te.text.length()]
	te.text_changed.connect(upd)
	upd.call()
	var g: = GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 12)
	v.add_child(g)
	var l1: = Label.new() ; l1.text = "Ses" ; g.add_child(l1)
	var vo: = _voice_option(el.voice_for(sp))
	vo.custom_minimum_size = Vector2(460, 0)
	g.add_child(vo)
	var l2: = Label.new() ; l2.text = "Model" ; g.add_child(l2)
	var mo: = _model_option(el.model_for(sp))
	g.add_child(mo)
	var st: Dictionary = el.settings_for(sp).duplicate()
	var sliders: = { }
	for k in [["stability", "Stabilite"], ["similarity", "Benzerlik"], ["style", "Stil abartısı"], ["speed", "Hız"]]:
		var ll: = Label.new()
		ll.text = k[1]
		g.add_child(ll)
		var hs: = HBoxContainer.new()
		g.add_child(hs)
		var sl: = HSlider.new()
		sl.min_value = 0.7 if k[0] == "speed" else 0.0
		sl.max_value = 1.2 if k[0] == "speed" else 1.0
		sl.step = 0.05
		sl.value = float(st.get(k[0], 0.5))
		sl.custom_minimum_size = Vector2(380, 24)
		hs.add_child(sl)
		var vl: = Label.new()
		vl.text = ("%.2fx" % sl.value) if k[0] == "speed" else ("%d%%" % int(sl.value * 100))
		hs.add_child(vl)
		var kk: String = k[0]
		sl.value_changed.connect(func(x): vl.text = ("%.2fx" % x) if kk == "speed" else ("%d%%" % int(x * 100)))
		sliders[kk] = sl
	var boost: = CheckBox.new()
	boost.text = "Speaker Boost"
	boost.button_pressed = bool(st.get("boost", true))
	g.add_child(Control.new())
	g.add_child(boost)
	var res: = _lbl(v, "", 15, Color(0.6, 1, 0.65))
	var bar: = HBoxContainer.new()
	bar.add_theme_constant_override("separation", 8)
	v.add_child(bar)
	var listen: = _btn("▶ Dinle", func(): _play_bytes(), Color(0.15, 0.3, 0.2))
	var save: = _btn("✔ Bu repliğe kaydet" if id != "" else "Farklı kaydet…", func(): _save_gen(id), Color(0.35, 0.25, 0.08))
	listen.disabled = true
	save.disabled = true
	var gen: Button
	gen = _btn("♪ Üret", func():
		var cur: = { "stability": sliders["stability"].value, "similarity": sliders["similarity"].value, "style": sliders["style"].value, "speed": sliders["speed"].value, "boost": boost.button_pressed }
		var vid: String = vo.get_item_metadata(vo.selected)
		var mid: String = mo.get_item_metadata(mo.selected)
		if te.text.strip_edges() == "":
			res.text = "Metin boş."
			return
		el.speaker_settings[sp] = cur
		el.speaker_model[sp] = mid
		if vid != "":
			el.speaker_voice[sp] = vid
		el.save_cfg()
		gen.disabled = true
		res.text = "Üretiliyor..."
		el.generate(te.text.strip_edges(), vid, mid, cur, func(ok: bool, data: PackedByteArray, err: String):
			if not is_instance_valid(gen):
				return
			gen.disabled = false
			if ok:
				_gen_bytes = data
				listen.disabled = false
				save.disabled = false
				res.text = "Hazır. Dinle; beğenirsen kaydet, beğenmezsen tekrar üret."
				_play_bytes()
				_update_el_btn()
			else:
				res.text = err), Color(0.3, 0.12, 0.38))
	bar.add_child(gen)
	bar.add_child(listen)
	bar.add_child(save)
	if SPEAKER_NAMES.has(sp):
		bar.add_child(_btn("★ Bu ses/ayarlar %s için kaydet" % SPEAKER_NAMES[sp], func():
			el.speaker_voice[sp] = vo.get_item_metadata(vo.selected)
			el.speaker_model[sp] = mo.get_item_metadata(mo.selected)
			el.speaker_settings[sp] = { "stability": sliders["stability"].value, "similarity": sliders["similarity"].value, "style": sliders["style"].value, "speed": sliders["speed"].value, "boost": boost.button_pressed }
			el.save_cfg()
			res.text = "Kaydedildi ✔ — %s artık bu sesle üretilecek." % SPEAKER_NAMES[sp], Color(0.15, 0.25, 0.4)))
	bar.add_child(_btn("Kapat", _close_overlay))

func _tmp_path() -> String:
	return OS.get_user_data_dir().path_join("son_uretim.mp3")

func _play_bytes() -> void:
	if _gen_bytes.is_empty():
		return
	var s: = AudioStreamMP3.new()
	s.data = _gen_bytes
	_player.stop()
	_player.stream = s
	_player.play()
	_playing_path = "yeni üretim.mp3"

func _save_gen(id: String) -> void:
	if _gen_bytes.is_empty():
		return
	var tmp: = _tmp_path()
	var f: = FileAccess.open(tmp, FileAccess.WRITE)
	f.store_buffer(_gen_bytes)
	f.close()
	if id != "":
		if _assign(id, tmp):
			_status.text = "Üretilen ses %s olarak kaydedildi." % id
		_close_overlay()
		_rebuild()
	else:
		var fd: = FileDialog.new()
		fd.file_mode = FileDialog.FILE_MODE_SAVE_FILE
		fd.access = FileDialog.ACCESS_FILESYSTEM
		fd.use_native_dialog = true
		fd.filters = PackedStringArray(["*.mp3 ; MP3"])
		fd.current_dir = OS.get_system_dir(OS.SYSTEM_DIR_DOWNLOADS)
		fd.current_file = "hirt_ses.mp3"
		add_child(fd)
		fd.file_selected.connect(func(p):
			DirAccess.copy_absolute(tmp, p)
			_status.text = "Kaydedildi: " + p
			fd.queue_free())
		fd.popup_centered_ratio(0.7)





var _dl_queue: Array = []
var _dl_ok: = 0
var _dl_fail: Array = []
var _dl_active: = 0
var _dl_total: = 0

func _process_download_list() -> void:
	var p: = voice_dir().path_join("indir.json")
	if not FileAccess.file_exists(p):
		return
	var j: Variant = JSON.parse_string(FileAccess.get_file_as_string(p))
	if not (j is Dictionary):
		print("[indir] indir.json okunamadı")
		return
	_dl_queue = (j as Dictionary).get("dosyalar", []).duplicate()
	_dl_total = _dl_queue.size()
	_dl_ok = 0
	_dl_fail.clear()
	print("[indir] %d dosya indirilecek" % _dl_total)
	_status.text = "Hazır sesler indiriliyor: 0 / %d" % _dl_total
	for k in mini(4, _dl_queue.size()):
		_dl_next()

func _dl_finish_check() -> void:
	if _dl_active > 0 or not _dl_queue.is_empty():
		return
	var p: = voice_dir().path_join("indir.json")
	DirAccess.rename_absolute(p, voice_dir().path_join("indir_tamam.json"))
	print("[indir] bitti: %d tamam, inemeyen: %s" % [_dl_ok, str(_dl_fail)])
	_status.text = "Hazır sesler eklendi: %d" % _dl_ok + ("" if _dl_fail.is_empty() else "   ·   inemeyen: " + ", ".join(_dl_fail))
	_rebuild()

func _dl_next() -> void:
	if _dl_queue.is_empty():
		_dl_finish_check()
		return
	var it: Dictionary = _dl_queue.pop_front()
	var id: = str(it.get("id", ""))
	var url: = str(it.get("url", ""))
	_dl_active += 1
	var r: = HTTPRequest.new()
	r.timeout = 25.0
	add_child(r)
	r.request_completed.connect(func(res: int, code: int, _h: PackedStringArray, data: PackedByteArray):
		r.queue_free()
		_dl_active -= 1
		print("[indir] %s sonuç=%d http=%d bayt=%d" % [id, res, code, data.size()])
		if res == HTTPRequest.RESULT_SUCCESS and code == 200 and data.size() > 2048:
			var tmp: = OS.get_user_data_dir().path_join("indirilen_%s.mp3" % id)
			var f: = FileAccess.open(tmp, FileAccess.WRITE)
			f.store_buffer(data)
			f.close()
			if _assign(id, tmp):
				_dl_ok += 1
			else:
				_dl_fail.append(id)
		else:
			_dl_fail.append("%s (%s)" % [id, "süresi doldu" if code == 403 else ("bağlantı hatası %d" % res if res != 0 else "http %d" % code)])
		_status.text = "Hazır sesler indiriliyor: %d / %d" % [_dl_ok + _dl_fail.size(), _dl_total]
		_dl_next())
	var err: = r.request(url)
	if err != OK:
		print("[indir] %s istek başlatılamadı: %d" % [id, err])
		r.queue_free()
		_dl_active -= 1
		_dl_fail.append(id)
		_dl_next()


func _speaker_option(with_none: bool) -> OptionButton:
	var ob: = OptionButton.new()
	ob.add_theme_font_size_override("font_size", 15)
	if with_none:
		ob.add_item("— karaktere atama —")
		ob.set_item_metadata(0, "")
	for sp in SPEAKER_NAMES:
		ob.add_item(SPEAKER_NAMES[sp])
		ob.set_item_metadata(ob.item_count - 1, sp)
	return ob


var _design_previews: Array = []

func _open_design() -> void:
	var v: = _make_overlay("+ Yeni ses oluştur (ElevenLabs Voice Design)", 860)
	if not el.linked:
		_lbl(v, "Önce üstteki \"ElevenLabs\" düğmesinden bağlan.", 15, Color(1, 0.6, 0.5))
	_lbl(v, "Sesin nasıl olmasını istediğini tarif et (Türkçe ya da İngilizce). Örnek: \"60 yaşlarında, kalın, boğuk ve sert sesli Türk erkek; ağır ve tehditkâr konuşur.\"", 14)
	var g: = GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 12)
	v.add_child(g)
	var l1: = Label.new() ; l1.text = "Ses adı" ; g.add_child(l1)
	var nm: = LineEdit.new()
	nm.placeholder_text = "ör. Kabadayı Rasim"
	nm.custom_minimum_size = Vector2(560, 0)
	g.add_child(nm)
	var l2: = Label.new() ; l2.text = "Tarif" ; g.add_child(l2)
	var desc: = TextEdit.new()
	desc.custom_minimum_size = Vector2(560, 80)
	desc.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	g.add_child(desc)
	var l3: = Label.new() ; l3.text = "Deneme metni" ; g.add_child(l3)
	var tx: = TextEdit.new()
	tx.text = "Bu mahallede kimse kimseye haraç vermez evlat. Hasan Abi'nin ocağı yerinde durdukça, bu kapıdan içeri adım atan hesabını verir. Çayını iç, sonra yoluna git."
	tx.custom_minimum_size = Vector2(560, 70)
	tx.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	g.add_child(tx)
	var l4: = Label.new() ; l4.text = "Karaktere ata" ; g.add_child(l4)
	var spo: = _speaker_option(true)
	g.add_child(spo)
	_lbl(v, "Deneme metni en az 100 karakter olmalı; kısa olursa ElevenLabs kendi metnini yazar. Önizleme üretmek kredi harcar.", 13, Color(0.7, 0.7, 0.75))
	var res: = _lbl(v, "", 15, Color(0.6, 1, 0.65))
	var list: = VBoxContainer.new()
	v.add_child(list)
	var bar: = HBoxContainer.new()
	v.add_child(bar)
	var gen: Button
	gen = _btn("Önizleme üret", func():
		if desc.text.strip_edges().length() < 20:
			res.text = "Tarifi biraz daha uzun yaz (en az 20 karakter)."
			return
		gen.disabled = true
		res.text = "Ses tasarlanıyor... (30 sn kadar sürebilir)"
		for c in list.get_children():
			c.queue_free()
		el.design_voice(desc.text.strip_edges(), tx.text, func(ok: bool, previews: Array, err: String):
			if not is_instance_valid(gen):
				return
			gen.disabled = false
			if not ok:
				res.text = err
				return
			_design_previews = previews
			res.text = "%d önizleme hazır. Dinle, beğendiğini kaydet." % previews.size()
			for i in previews.size():
				var pv: Dictionary = previews[i]
				var row: = HBoxContainer.new()
				list.add_child(row)
				var lab: = Label.new()
				lab.text = "Önizleme %d  (%.1f sn)" % [i + 1, float(pv["sure"])]
				lab.custom_minimum_size = Vector2(200, 0)
				row.add_child(lab)
				row.add_child(_btn("▶ Dinle", func():
					_gen_bytes = pv["bytes"]
					_play_bytes(), Color(0.15, 0.3, 0.2)))
				row.add_child(_btn("✔ Bu sesi kaydet", func():
					var vname: = nm.text.strip_edges()
					if vname == "":
						vname = "HIRT sesi %d" % (randi() % 1000)
					res.text = "Kaydediliyor..."
					el.save_designed(vname, desc.text.strip_edges(), str(pv["id"]), func(ok2: bool, vid: String, err2: String):
						if not ok2:
							res.text = err2
							return
						var sp: String = spo.get_item_metadata(spo.selected)
						if sp != "":
							el.speaker_voice[sp] = vid
						el.save_cfg()
						res.text = "\"%s\" ElevenLabs hesabına kaydedildi%s. Ses listelerinde artık görünüyor." % [vname, (" ve %s karakterine atandı" % SPEAKER_NAMES[sp]) if sp != "" else ""]), Color(0.35, 0.25, 0.08)))), Color(0.3, 0.12, 0.38))
	bar.add_child(gen)
	bar.add_child(_btn("Kapat", _close_overlay))



func _open_voice_settings(sp: String) -> void:
	var v: = _make_overlay("Ses ayarları · %s" % SPEAKER_NAMES.get(sp, sp), 820)
	_lbl(v, "Bu ayarlar \"♪ Üret\" ve \"Hepsini yeni sesle üret\" için kullanılır. Kaydettikten sonra mevcut replikleri yeni ayarla yeniden üretebilirsin.", 14)
	var g: = GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 12)
	v.add_child(g)
	var l1: = Label.new() ; l1.text = "Ses" ; g.add_child(l1)
	var vo: = _voice_option(el.voice_for(sp))
	vo.custom_minimum_size = Vector2(460, 0)
	g.add_child(vo)
	var l2: = Label.new() ; l2.text = "Model" ; g.add_child(l2)
	var mo: = _model_option(el.model_for(sp))
	g.add_child(mo)
	var st: Dictionary = el.settings_for(sp).duplicate()
	var sliders: = { }
	for k in [["stability", "Stabilite"], ["similarity", "Benzerlik"], ["style", "Stil abartısı"], ["speed", "Hız"]]:
		var ll: = Label.new()
		ll.text = k[1]
		g.add_child(ll)
		var hs: = HBoxContainer.new()
		g.add_child(hs)
		var sl: = HSlider.new()
		sl.min_value = 0.7 if k[0] == "speed" else 0.0
		sl.max_value = 1.2 if k[0] == "speed" else 1.0
		sl.step = 0.05
		sl.value = float(st.get(k[0], 0.5))
		sl.custom_minimum_size = Vector2(380, 24)
		hs.add_child(sl)
		var vl: = Label.new()
		var kk: String = k[0]
		vl.text = ("%.2fx" % sl.value) if kk == "speed" else ("%d%%" % int(sl.value * 100))
		hs.add_child(vl)
		sl.value_changed.connect(func(x): vl.text = ("%.2fx" % x) if kk == "speed" else ("%d%%" % int(x * 100)))
		sliders[kk] = sl
	var boost: = CheckBox.new()
	boost.text = "Speaker Boost"
	boost.button_pressed = bool(st.get("boost", true))
	g.add_child(Control.new())
	g.add_child(boost)
	var push: = CheckBox.new()
	push.text = "Bu ayarları ElevenLabs hesabındaki sese de yaz (yalnızca kendi seslerin)"
	g.add_child(Control.new())
	g.add_child(push)
	var l3: = Label.new() ; l3.text = "Deneme cümlesi" ; g.add_child(l3)
	var test: = LineEdit.new()
	var lines: = _lines_of(sp)
	test.text = str(lines[0][2]) if not lines.is_empty() else "Bu mahallede kimse kimseye haraç vermez."
	g.add_child(test)
	var res: = _lbl(v, "", 15, Color(0.6, 1, 0.65))
	var cur: = func() -> Dictionary:
		return { "stability": sliders["stability"].value, "similarity": sliders["similarity"].value, "style": sliders["style"].value, "speed": sliders["speed"].value, "boost": boost.button_pressed }
	var bar: = HBoxContainer.new()
	v.add_child(bar)
	bar.add_child(_btn("▶ Dene (kısa üretim)", func():
		res.text = "Deneme üretiliyor..."
		el.generate(test.text, vo.get_item_metadata(vo.selected), mo.get_item_metadata(mo.selected), cur.call(), func(ok: bool, data: PackedByteArray, err: String):
			if not is_instance_valid(res):
				return
			if ok:
				_gen_bytes = data
				_play_bytes()
				res.text = "Çalıyor. Beğendiysen Kaydet."
				_update_el_btn()
			else:
				res.text = err), Color(0.15, 0.3, 0.2)))
	var regen_holder: = HBoxContainer.new()
	bar.add_child(_btn("✔ Kaydet", func():
		el.speaker_voice[sp] = vo.get_item_metadata(vo.selected)
		el.speaker_model[sp] = mo.get_item_metadata(mo.selected)
		el.speaker_settings[sp] = cur.call()
		el.save_cfg()
		res.text = "Kaydedildi ✔"
		if push.button_pressed:
			el.push_voice_settings(el.voice_for(sp), cur.call(), func(ok: bool, err: String):
				if is_instance_valid(res):
					res.text = "Kaydedildi ✔ — ElevenLabs'teki sese de yazıldı." if ok else "Kaydedildi ✔ — ama ElevenLabs'e yazılamadı: " + err)
		for c in regen_holder.get_children():
			c.queue_free()
		var ls: = _lines_of(sp)
		if not ls.is_empty():
			var chars: = 0
			for L in ls:
				chars += str(L[2]).length()
			regen_holder.add_child(_btn("Mevcut %d repliği yeni ayarla üret (≈%d kredi)" % [ls.size(), chars], func(): _regen_speaker(sp), Color(0.3, 0.12, 0.38))), Color(0.35, 0.25, 0.08)))
	bar.add_child(_btn("Geri", _open_settings))
	v.add_child(regen_holder)



func _confirm_together(sps: Array, voice_sp: String) -> void:
	var lines: Array = []
	for sp in sps:
		lines += _lines_of(sp)

	var ordered: Array = []
	for scn in SCENES:
		for L in scn[1]:
			if lines.has(L):
				ordered.append(L)
	var chars: = 0
	for L in ordered:
		chars += str(L[2]).length() + 2
	var v: = _make_overlay("◎ Birlikte oku", 760)
	_lbl(v, "Anlatıcının ve bizim (Ben) %d repliğimiz TEK seferde, aynı sesle (%s) baştan sona okunur; sonra uygulama sesi repliklere böler ve her birini yerine kaydeder. Böylece hepsinin tonu birebir aynı olur." % [ordered.size(), _voice_name(el.voice_for(voice_sp))], 15)
	_lbl(v, "Ses ve ayarlar: Anlatıcı'nın ayarları (ElevenLabs → Anlatıcı → Ayarlar). Yaklaşık %d kredi." % chars, 14, Color(0.8, 0.8, 0.85))
	var res: = _lbl(v, "", 15, Color(0.6, 1, 0.65))
	var bar: = HBoxContainer.new()
	v.add_child(bar)
	var go: Button
	go = _btn("Başlat", func():
		go.disabled = true
		res.text = "Okunuyor... (birkaç saniye sürebilir)"
		_read_together(ordered, voice_sp, func(msg: String):
			if is_instance_valid(res):
				res.text = msg
			if is_instance_valid(go):
				go.disabled = false), Color(0.15, 0.35, 0.2))
	bar.add_child(go)
	bar.add_child(_btn("Kapat", _close_overlay))

func _voice_name(vid: String) -> String:
	for c in el.voice_choices():
		if c[1] == vid:
			return str(c[0])
	return vid

func _read_together(lines: Array, voice_sp: String, done: Callable) -> void:
	_read_together_test(lines, func(text, v, m, st, cb): el.generate_timed(text, el.voice_for(voice_sp), el.model_for(voice_sp), el.settings_for(voice_sp), cb), done)

func _read_together_test(lines: Array, gen: Callable, done: Callable) -> void:
	var sep: = "\n\n"
	var text: = ""
	var spans: Array = []
	for L in lines:
		var t: = str(L[2]).strip_edges()
		if text != "":
			text += sep
		spans.append([text.length(), text.length() + t.length()])
		text += t
	gen.call(text, "", "", { }, func(ok: bool, mp3: PackedByteArray, al: Dictionary, err: String):
		if not ok:
			done.call(err)
			return
		var chars: Array = al.get("characters", [])
		var st: Array = al.get("character_start_times_seconds", [])
		var en: Array = al.get("character_end_times_seconds", [])
		if chars.size() != text.length() or st.size() != chars.size():
			print("[birlikte] hizalama uzunluğu farklı: %d / %d" % [chars.size(), text.length()])
			done.call("Zaman bilgisi metinle eşleşmedi; tekrar dene.")
			return
		var fr: = Mp3Cut.frames(mp3)
		var n_ok: = 0
		for i in lines.size():
			var a: int = spans[i][0]
			var b: int = spans[i][1] - 1
			var t0: float = float(st[a])
			var t1: float = float(en[b])

			var prev_end: float = float(en[spans[i - 1][1] - 1]) if i > 0 else 0.0
			var next_start: float = float(st[spans[i + 1][0]]) if i + 1 < lines.size() else t1 + 0.6
			var c0: = maxf(0.0, maxf((prev_end + t0) * 0.5, t0 - 0.35))
			var c1: = minf((t1 + next_start) * 0.5, t1 + 0.45)
			var seg: = Mp3Cut.cut(mp3, fr, c0, c1)
			var tmp: = OS.get_user_data_dir().path_join("birlikte_%s.mp3" % lines[i][0])
			var f: = FileAccess.open(tmp, FileAccess.WRITE)
			f.store_buffer(seg)
			f.close()
			print("[birlikte] %s %.2f-%.2f sn, %d bayt" % [lines[i][0], c0, c1, seg.size()])
			if _assign(str(lines[i][0]), tmp):
				n_ok += 1
		var full: = OS.get_user_data_dir().path_join("birlikte_tamami.mp3")
		var ff: = FileAccess.open(full, FileAccess.WRITE)
		ff.store_buffer(mp3)
		ff.close()
		_rebuild()
		_update_el_btn()
		done.call("Bitti ✔ %d replik aynı sesle kaydedildi. Dinleyerek kontrol et." % n_ok))
