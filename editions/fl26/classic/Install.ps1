param([Parameter(Mandatory=$true)][string]$SiderDir,[switch]$SkipPalette,[switch]$SkipGlow)
. (Join-Path $PSScriptRoot 'scripts\Common.ps1')
. (Join-Path $PSScriptRoot 'scripts\Check-FL2026.ps1')
$root=[IO.Path]::GetFullPath($SiderDir)
$iniPath=Get-ContainedPath $root 'sider.ini'
if(!(Test-Path -LiteralPath $iniPath -PathType Leaf)){throw 'Select the SiderAddons folder containing sider.ini.'}
Test-FL2026Executable (Join-Path (Split-Path -Parent $root) 'FL_2026.exe')
$encoding=[Text.Encoding]::GetEncoding(28591)
$iniBytes=[IO.File]::ReadAllBytes($iniPath)
$hasBom=($iniBytes.Length -ge 3 -and $iniBytes[0] -eq 239 -and $iniBytes[1] -eq 187 -and $iniBytes[2] -eq 191)
$ini=$encoding.GetString($iniBytes)
if($hasBom){$ini=$ini.Substring(3)}
foreach($setting in @('livecpk','lua')){
    if($ini -match ('(?mi)^[ \t]*'+$setting+'\.enabled[ \t]*=[ \t]*0(?:[ \t;]|$)')){throw "Enable $setting in sider.ini before installing."}
}
$manifest=Get-Content -LiteralPath (Join-Path $PSScriptRoot 'manifest.json') -Raw | ConvertFrom-Json
if($manifest.target_game -ne 'SP Football Life 2026'){throw 'Expected the FL26 package.'}
$classic = $manifest.edition -eq 'classic'
$glowFiles=@('modules/TouchlineLight.lua','modules/TouchlineLight.dll')
$modulePayload=$glowFiles+@(
    'modules/TouchlineMenuColors.lua',
    'modules/TouchlineClassicLauncher.lua',
    'modules/TouchlineClassicML.bin',
    'modules/TouchlineClassicBAL.bin',
    'modules/TouchlineMLDashboard.lua',
    'modules/TouchlineMLDashboard/MLMainManu.json',
    'modules/TouchlineMLDashboard/MLRestoreBackground.json',
    'modules/TouchlineMLDashboard/RankingReturn.json',
    'modules/TouchlineMLDashboard/modeMainMenuFl.bin',
    'modules/TouchlineMLDashboard/modeMainMenuBAL.bin'
)
$changes=@();$seen=@{}
# Validate the entire payload before changing anything in the target game.
foreach($item in $manifest.files){
    if($seen.ContainsKey($item.path)){throw 'Duplicate manifest path'};$seen[$item.path]=$true
    if($item.path -notmatch '^livecpk/TouchlinePrologue2/' -and $item.path -notin $modulePayload -and
        $item.path -notin @('content/touchline-menu/map_exe.txt','content/touchline-menu/ui_bin_colors.ini')){throw 'Unexpected payload path'}
    if($SkipGlow -and $item.path -in $glowFiles){continue}
    $source=Get-ContainedPath $PSScriptRoot $item.path
    $target=Get-ContainedPath $root $item.path
    if(!(Test-Path -LiteralPath $source -PathType Leaf) -or (Get-Sha $source) -ne $item.sha256){throw "Package checksum failed: $($item.path)"}
    $changes+=@{path=$item.path;source=$source;after=$item.sha256;before=$(if(Test-Path -LiteralPath $target){Get-Sha $target}else{$null})}
}
if(!$SkipGlow){
    foreach($file in $glowFiles){if(!$seen.ContainsKey($file)){throw "Incomplete badge glow package. Missing $file"}}
}
# Earlier development builds installed this obsolete override. Remove only a
# known development copy; never remove an independently modified file.
foreach($item in $manifest.retired){
    $target=Get-ContainedPath $root $item.path
    if(Test-Path -LiteralPath $target){
        $hash=Get-Sha $target
        if($item.known_sha256 -notcontains $hash){throw "An independently edited obsolete override exists: $($item.path). Move it aside before installing."}
        $changes+=@{path=$item.path;source=$null;after=$null;before=$hash}
    }
}
$newline=if($ini.Contains("`r`n")){"`r`n"}else{"`n"}
$clean=[regex]::Replace($ini,'(?mi)^[ \t]*cpk\.root[ \t]*=[ \t]*"\.\\livecpk\\TouchlinePrologue2"[^\r\n]*(\r?\n|$)','')
$clean=[regex]::Replace($clean,'(?mi)^[ \t]*lua\.module[ \t]*=[ \t]*"(?:\.[\\/])?(?:TouchlineLight|TouchlineMenuColors|TouchlineMLDashboard|MLMenuLayoutTrial|TouchlineClassicLauncher|TouchlineLauncher)\.lua"[^\r\n]*(\r?\n|$)','')
# All required assets now live in the Touchline root. Disable the former
# fallback packs and duplicate palette runtime, keeping their files on disk.
$legacyRoots='(?mi)^[ \t]*cpk\.root[ \t]*=[ \t]*"\.\\livecpk\\(?:MenuC1987|UIColors|TouchlinePrologue)"[^\r\n]*'
$clean=[regex]::Replace($clean,$legacyRoots,'; Disabled by Touchline standalone: $0')
if(!$SkipPalette){$clean=[regex]::Replace($clean,'(?mi)^[ \t]*lua\.module[ \t]*=[ \t]*"UIColors\.lua"[^\r\n]*','; Disabled by Touchline standalone: $0')}
# The stock FL 2026 switcher writes green into four entries of this same
# palette after startup. Keep the theme as the single owner of those colors.
if(!$SkipPalette){$clean=[regex]::Replace($clean,'(?mi)^[ \t]*lua\.module[ \t]*=[ \t]*"switcher[\\/]SPcolor\.lua"[^\r\n]*','; Disabled by Touchline FL 2026 palette: $0')}
if($SkipPalette){
    # Only restore entries explicitly disabled by this installer or its 3.1 predecessor.
    $clean=[regex]::Replace($clean,'(?mi)^; Disabled by Touchline standalone: (?=[ \t]*(?:lua\.module[ \t]*=[ \t]*"UIColors\.lua"|cpk\.root[ \t]*=[ \t]*"\.\\livecpk\\UIColors"))','')
    $clean=[regex]::Replace($clean,'(?mi)^; Disabled by Touchline FL 2026 palette: (?=[ \t]*lua\.module[ \t]*=[ \t]*"switcher[\\/]SPcolor\.lua")','')
}
$section=[regex]::Match($clean,'(?mi)^[ \t]*\[sider\][^\r\n]*(?:\r?\n|$)')
if(!$section.Success){throw 'Missing [sider] section in sider.ini.'}
$bodyStart=$section.Index+$section.Length
$nextSection=[regex]::Match($clean.Substring($bodyStart),'(?m)^[ \t]*\[')
$bodyLength=if($nextSection.Success){$nextSection.Index}else{$clean.Length-$bodyStart}
$body=$clean.Substring($bodyStart,$bodyLength)
$body=[regex]::Replace($body,'(?mi)^[ \t]*luajit\.ext\.enabled[ \t]*=[^\r\n]*(\r?\n|$)','')
$careerModule = if ($classic) { 'TouchlineClassicLauncher.lua' } else { 'TouchlineMLDashboard.lua' }
$entries=@(
    'cpk.root = ".\livecpk\TouchlinePrologue2"'
    'luajit.ext.enabled = 1'
    ('lua.module = "' + $careerModule + '"')
    if(!$SkipPalette){'lua.module = "TouchlineMenuColors.lua"'}
    if(!$SkipGlow){'lua.module = "TouchlineLight.lua"'}
) -join $newline
$prefix=if($section.Value -match '\n$'){''}else{$newline}
$updated=$clean.Substring(0,$bodyStart)+$prefix+$entries+$newline+$body+$clean.Substring($bodyStart+$bodyLength)
$backup=Get-ContainedPath $root ('TouchlineMenu-backups\'+(Get-Date -Format 'yyyyMMdd-HHmmss-fff'))
try {
    if(Test-Path -LiteralPath $backup){throw 'Backup already exists. Retry in a moment.'}
    [IO.Directory]::CreateDirectory($backup) | Out-Null
} catch {
    $message = "Could not create the backup folder '$backup'. " +
        'Installation stopped before writing menu files or Sider settings. ' +
        'Check that SiderAddons is writable and that TouchlineMenu-backups is a folder if it already exists. ' +
        'For a game installed under Desktop or OneDrive, check Windows Security > Protection history for blocked writes.'
    throw "$message $($_.Exception.Message)"
}
# Create matching local Sider text overlays for the Classic Player Menu.
# Original game files are read-only. Only recognised table hashes are accepted.
function New-PrologueTable([byte[]]$encoded,$recipe) {
    $sha=[Security.Cryptography.SHA256]::Create()
    $reader=[IO.MemoryStream]::new($encoded,18,($encoded.Length-22),$false)
    $raw=[IO.MemoryStream]::new()
    $out=[IO.MemoryStream]::new()
    try {
        if([BitConverter]::ToString($sha.ComputeHash($encoded)).Replace('-','') -ne $recipe[2]){throw 'Unknown language table'}
        $inflate=[IO.Compression.DeflateStream]::new($reader,[IO.Compression.CompressionMode]::Decompress)
        try {$inflate.CopyTo($raw)} finally {$inflate.Dispose()}
        $a=$raw.ToArray()
        $h=8+69*12
        $start=[BitConverter]::ToInt32($a,$h)
        $size=[BitConverter]::ToInt32($a,($h+4))
        $pos=$start+8+174*12
        $end=$start+$size
        $b=[byte[]]::new($a.Length+32)
        [Buffer]::BlockCopy($a,0,$b,0,$pos)
        [Buffer]::BlockCopy($a,$pos,$b,($pos+12),($end-$pos))
        [Buffer]::BlockCopy($a,$end,$b,($end+32),($a.Length-$end))
        # Group 11, entry 423. Keep the following groups aligned.
        [BitConverter]::GetBytes(423).CopyTo($b,$pos)
        $b[$pos+4]=9
        $b[$pos+6]=8
        [BitConverter]::GetBytes(($size+12)).CopyTo($b,($pos+8))
        [Text.Encoding]::ASCII.GetBytes('Prologue').CopyTo($b,($end+12))
        [BitConverter]::GetBytes(($size+21)).CopyTo($b,($h+4))
        [BitConverter]::GetBytes(175).CopyTo($b,$start)
        for($i=8;$i -lt (8+208*12);$i+=12){
            $offset=[BitConverter]::ToInt32($a,$i)
            if($offset -gt $start){[BitConverter]::GetBytes(($offset+32)).CopyTo($b,$i)}
        }
        for($i=$start+16;$i -lt $pos;$i+=12){
            [BitConverter]::GetBytes(([BitConverter]::ToInt32($a,$i)+12)).CopyTo($b,$i)
        }
        if([BitConverter]::ToString($sha.ComputeHash($b)).Replace('-','') -ne $recipe[3]){throw 'Generated label verification failed'}
        $out.Write($encoded,0,8)
        $out.Write([byte[]]::new(4),0,4)
        $out.Write([BitConverter]::GetBytes($b.Length),0,4)
        $out.Write([byte[]]@(120,156),0,2)
        $deflate=[IO.Compression.DeflateStream]::new($out,[IO.Compression.CompressionMode]::Compress,$true)
        try {$deflate.Write($b,0,$b.Length)} finally {$deflate.Dispose()}
        $out.Write([byte[]]$recipe[4],0,4)
        $out.Position=8
        $out.Write([BitConverter]::GetBytes([int]($out.Length-16)),0,4)
        return ,$out.ToArray()
    } finally {$out.Dispose();$reader.Dispose();$raw.Dispose();$sha.Dispose()}
}
function Get-PrologueOverlays {
    $recipes=ConvertFrom-Json '{"25262b":[274384424,{"ara":[2048,544394,"6cb31a6438a97ca2f2127411225f1a485d447514dc73a472199ddb0b81bcc995","eed91fd2bcd4dcb845d02f295ba177adb6c342a6a7239f9bf169789aeaa67f07",[194,127,212,165]],"bra":[251181056,486149,"70b056a37cd62c2b59b8beb71a41a2236173eb9eb94db7da411ff995b3af4add","51e638cad4d18ba46880e2811eb30b8e9415c826bfd7c6e9891ca31dc46da711",[207,10,48,9]],"chi":[251668480,456924,"0e83c1ddd05a25b9dcc45b2160ed663ff6b24bd725fa2e9f24b1ff562de5084d","5daabf947f35c05f081688521df49d922edeb56421960d2a80dfd01eb53d287c",[23,73,125,57]],"eng":[266366976,475769,"2478901f1bcb2c6cdf16f0918198e7ac770fee693a5334e50dae065e2ad6a880","012c8328135c12dc7156edbb6a92b44d16a9683e7c1899043dde6a87bb244202",[50,20,85,142]],"fra":[266844160,499743,"0780bf0b0495b6c5b9d74cd2c10ef22b7217a4d41193e4d1997bc494474cf02b","88cd739b89c236d3eb9cecdd888d5eec58922582a269995310a61554ce9a9d42",[253,87,255,229]],"ger":[267345920,517494,"9322081aadfaf128dcba1551a5475f55af1a6dc9b1c2d38be8ed4910a4cd7983","5c8c3ce8e6eea11e08cb51be17691b7afcaa4404eb8f120decb7e3619772838d",[17,211,61,208]],"gre":[267864064,638712,"596ef03e932c09fd63e51cf8fe0981a7ecb9dce58ca55810442498fcb7de2e47","0b3b986e1f4fc982a74a4bce011d8f5b9ebbdac2e4b329fa3c459eab362b5e5c",[72,249,58,249]],"ita":[268503040,487397,"71ca5885463530d5914aaa1223d88625cabcf907d97d29d5cf81400c2846c56d","7dc827e844ccbd8967e9dd6b8f5dbc31aba0981af1cb4da2d8e64b53cf2900f6",[85,133,81,168]],"jpn":[268990464,463338,"1491ef170f478e1e1e6d275472b719e12dbfc1d53b0a3dce542d66802bd35eb5","9a53786d0a4a2a5191494c3ba57314ebc1bbba36a921b8c25d99beb0f30ab013",[24,236,155,192]],"kor":[269455360,456705,"fdb0b6b5ba8c31ec8fade14487cb3840ab412e8365a060a94f9a5d13f5fe5d52","58cfda6b5740c65e5e3cc549cd2f8df2cea50670654c797506e2f96cdcf6d6cf",[203,216,119,175]],"mex":[269914112,494513,"07f8488501ce42052dc1e81534f14ef586122f93a0e271a366fc5db30b115d11","f6a922da728c675f38e201c80d6a50a08a34cbb715da2386c98c58d93dacc52b",[128,24,7,229]],"nld":[270409728,504820,"745a06aad62e0b9f3ab9bee9312cfa42235ace1d43cf6c224d7bab2060f5a125","9227a2f9bb7bfe427c1781e974bd6cc585b453f9cbf6a57ee32864aa6b7d1a2f",[177,71,214,185]],"por":[270915584,499735,"70cf422f0347df08d8dfa6983e851590de63fec0f083e6a9da8ae48b78b9ce45","0d601c1bc61d4acbbbf6053d1bc4c11f620db88d0fc03a355b91bdc3ecef9943",[205,79,225,168]],"rus":[271417344,618863,"8b5af93a0eebb988cd28ab961ab9b99a6517929866a7932ca9b7ae6fcda7d9ce","0e84c28835e80988ec161dc9fa11ab7baa26a7792e7b4cbbb1556b636d75c8ea",[82,46,113,96]],"spa":[272037888,490884,"ef7e917578715541d394dcfbdbc56172874ba3e4592b43e00047e3ade9138af9","fef0cf81edc15b09a68a66bbb64449076eb87af6f16fd8d66708a7ce7d1be9cd",[218,12,243,159]],"swe":[272529408,476418,"cdaa62cf72ebec9fd3f5a534f5f0f819af6e966f8493684cfbb1a22cbeffa512","9f408a8e0fdc6cf5d9e095a57eaddaf1d4eaf00258d9dd0f496fe1cbe942e70e",[223,108,208,217]],"tur":[273006592,503947,"25206e2fdd4ee53afacc229319ddbcc14024f67ec9d6a825a3daae0285113d76","528d18748773b6a078e87ad5b2d664beab2798a843b3c8b3fd73765f8d86894d",[174,129,159,40]],"zha":[273512448,457415,"94e2807625bc782081374608c9a8358660196ef608f7b01399f8140aa2489a8e","f3d56ec5d11423337a300d60d13ea9c77e796d03d9b79ae1ba097771dd65164a",[185,119,133,239]]}],"25262a":[201489704,{"ara":[2048,544394,"b768fa2f52966246666a12d1c7499bd582a93b6c1e144dbdf776ece61343a82e","aeb26151dada553063f7481719b73ee459b83f4628289ddc90dda3a4e7d29786",[92,3,212,163]],"bra":[179232768,486150,"dba8cb4024b6793b2976219bf4decdc990b001b414f558ca0a3ca3083babcda4","9c7ce34de934f383e1e37f18c7534927a2942dd6180bcec80028081c17acc379",[167,74,48,7]],"chi":[179720192,456924,"0c6eb5948bed6d4dda442018dc86fd90e108531ccad9c9fb28c7760d6b27f645","6d736bcc9f8cde3bf70b30903c7fa92cdb3c49d05bd8297484422e07f8631a8c",[134,211,125,55]],"eng":[193495040,475769,"0701bc27fd544813d891e775892157bdf54e5a6dc026ee19be8000bcda132286","8d6fa7ba4147b933d1e3923ebde64399c715ee304e6f44beae1db2df58a6840f",[80,63,85,140]],"fra":[193972224,499743,"e02616a9ed27b67b88f3605d1bc72e14f3036f70a6a413e780e1c8124adf8481","ab926d27a3ad744b25e1df3d20554017c8f52d64a03a1485478e0ae07abbb553",[158,144,255,227]],"ger":[194473984,517494,"ba7d0105f44c372246887cb977b7626e4cba88efec274aad9de6a973423aa7d4","d010907ebf4371444e01908b50a81b64e93eeefb7252eacd75b2d736de3433d4",[198,121,61,206]],"gre":[194992128,638712,"7053840a65642d976650018a4802b8c51df446d9a3c666cf07bc23324e274691","0c6bb9dfbe2f38027b391a5f7a7b98881754de383a9f862f8fa52beeb8509972",[138,138,58,247]],"ita":[195631104,487398,"c9471f55214d0bab8a90a12cb6f6cb38a5754476ec3d5abdb5a4e56a9d732644","afe4b6caac70447283ad34e16231611d413d171c9458b5595416dcb5b247177e",[48,48,81,166]],"jpn":[196118528,463338,"230722b27fc9d4e9cdecbea0bd1e2eb7122696fcc349e4fd07cfe1a426f42e38","a85aebcbc3e87819ad2c0510e27fd12067185c2bea24a2a7cd6493d522248bb7",[132,33,155,190]],"kor":[196583424,456704,"d0ff7dfa8eab9fbff6b6dd2929bce66c53fc9b65974c776a03deddd4f96e3584","18981c933d89f72b0396b6c0939be54ae612ad008bb2e190f0799c4af5985f6f",[151,223,119,173]],"mex":[197040128,494513,"3d7c3a159e2cc542786b81fc5aead927c175f5906a477bf3dc7aeeb806234bfe","9d377f9d07cebecbffe7f69b6c95fb51507c1f61857f28f0655e08b425f3d692",[66,249,7,227]],"nld":[197535744,504820,"547d3f247f904f85cd2909aa3519a026c1c95b31e91fbaf9ef7bbaa620330737","4d053fbbed4e164c1b3f6627a13b20d52a29882bdd43c81c53af71a6068e4c04",[94,156,214,183]],"por":[198041600,499735,"801058a2f5d892eb0d4b3d544341fe03ee2dba03705f255869e9fa0dfef82654","d475c06d55d149570c69d70222754c9f3746085ed058216ee205c7d523a3b567",[165,62,225,166]],"rus":[198543360,618863,"f146b99b45700b8e845864cd0961f619202eecc1d7142f4186be0740e9ab79f0","40967de2596e022ce68ff22366c011c79a43ab4bf594866ce4e098900b708a20",[26,0,113,94]],"spa":[199163904,490884,"cdeecf845238c06a6cae4620fc74116f7d98ac06d0120ef351c9538bdfee7102","a47a7af09c23adb86bdac3221a2cf34b0c88853f19efa48320550a219bc9ec0d",[155,248,243,157]],"swe":[199655424,476419,"d83e7bf79f18a19bd5d289b17e056af3c8eabcfa46ba167eb2f71c7bc7597488","2d7a8872f77b24aa25cf84fbbdc1dfc51d003f8012565b4ea31c975c4d627df2",[217,35,208,215]],"tur":[200132608,503947,"fa4808e2516e015e97995418dc0d404570eab2d8460b357e191ec9c22e07acb5","166c16f30c4d7d74d4150e6da6b5d6ceee98e5a4b353a7b93a58eed41261f5fa",[114,56,159,38]],"zha":[200638464,457415,"c45ea1537bbadd7f29ca4267fd70e78252890de1b3df4830c6693666344eaf54","3da7f9892e5b99d329aa885e271e3f245386b307edcc5ffb7d94cddfed0ee362",[41,223,133,237]]}],"25262":[187623632,{"ara":[2048,544393,"03df2f377653defafba622e61699bee74651bcc3a6f880c3bafc850287cf1967","3bd6e9ea9ca32e6e46179ed43a5915b4a84920b6b0610b901f477219c136c4fa",[245,120,212,161]],"bra":[137160704,486150,"9266435d6a0750fb5ca55ca113746e7100e27836f124a1e5d815f70a6f0e7013","a03b7ec60fd46dcfa1ce55c2d34f7b1024142637203be4645599eae888d28771",[127,138,48,5]],"chi":[137648128,456925,"20a6a235c223c9a9f3009a4e0ba500bab51e1e84634000b6c161f731bbbfa453","38bfa27a13051b42cf88295f5dff5b1c80ea2431b2d587a30c10bc690fc063c2",[246,93,125,53]],"eng":[176914432,475769,"79ac89eb38ec0e53974c2716fe72ba5d1a041ea143f14311f2402cfb4b65dd6e","150dd598693c481b809a1260e5b54556109fa6e9f1d73216a01755afb5506989",[110,106,85,138]],"fra":[177391616,499744,"1347facc8024bc2cec527760b1d07fcf681aff1795157c900bcd51bfad9a62df","3775d31f106d3b76c72d2b1cdf52359f454da0ca362e703a29391ad0d3c00b8d",[63,201,255,225]],"ger":[177893376,517494,"0c51bfa2db3b473ccc46cb74b740bf8e27c18be4ffa2433791228decc9abc236","5e0b547f28bc531342358a022e739ac0eefbec8f8eb1b8a35f93c5038a5cd10d",[123,46,61,204]],"gre":[178411520,638713,"ca1d71c619ec24e4d5205404e51365b54515d92fab4f293f591d845523490f80","2e6442cdbeeeb2e76af544fea327ba2dbb0699f3bc804db6df27f91b3f991461",[204,27,58,245]],"ita":[179050496,487400,"73c227bd10022ff720f78a26791a9f17935f9f4e8a5ef8d4782efe59dce2a076","7db913e7480d175981599baa83eddaa24b385b42e87cd03a9b456f9d508e2c5c",[10,219,81,164]],"jpn":[179537920,463338,"722cc86fbcf7ba2d39ff334b4dd84d5c02096543c4eeee8475bed226b644094f","52a980a0ad7ada9d28b490b98a258aaeaf2201facf2bcba81d4e7f4e92ec3573",[239,86,155,188]],"kor":[180002816,456706,"350137329cf5db3eb78bb9b6539c7ed62b4d2dd44a60a7bfa5097f8e433a79a8","a5f25cae689ae7228fea295cc8e54b9df09a679bc5a9be488aef8cf313fd0066",[99,230,119,171]],"mex":[180461568,494514,"bebacee242dc9731b82dcaa5bf5f9ea7f749f321603d3cf070ca4e976c807747","bcc059eb0fdc91d4465c6a8c2e93950c7c38bda8467932f7558f96ed353bec4e",[5,218,7,225]],"nld":[183578624,504820,"79035adc03da9a7538071bf3c4092d9b8801e46fb7b6cab6db3784b75f557cf0","3b502fff3eb84a11a04338b1ae58ba1f2ddb38170839d8436e0643abff9e3703",[11,241,214,181]],"por":[184084480,499735,"e8b5d6def40cd9301f32b10a215fc075a19a3fb1b39c976a55e736982e661dba","0ac3e731bd47c002f55f433463a007faa7acf9c31f0622fb7a8ce95c1f0b47d1",[125,45,225,164]],"rus":[184586240,618863,"2a629ecca86e81362f18d6911ccccb15f337977cea36683356b5d2c199ad2831","b9977b955307ce2a8bb2ce996b5817a84582373c6f40d90b9a8387441e5a7ce0",[225,195,113,92]],"spa":[185206784,490883,"f0fcdda4ac952a6a28c7db7a460d12cf8a0fef5f5ef42d78ba13abe72c79d68c","9c10a0afa5bef1dbeadf38362f7ccc9b1fb0da3d8600e00e8b0c3bf3af7352c8",[93,228,243,155]],"swe":[185698304,476418,"aad72c112b8a2f4cdc5b8516b272d6010bf59ff16b673633f8ed9322980e9b43","71e6a3c75897a27fc314b4c198f32b42601c20573d8f00ac998395bae8398b70",[210,218,208,213]],"tur":[186175488,503947,"162773daf5c2b8d282f86588a7db97b87cb14d988e322a76427f746b34171fa0","ef62e41ab7936c4b0e09d8d605793327f500443f2f41ce582f0fe1502b410b4e",[53,239,159,36]],"zha":[186681344,457415,"e7380c2239937223a5cf4eec5d681e52b9362acf57b1f80276100c2468e5a21c","56984cea0eaf61c67b35e90bf5e352c28d285ba6ddef34864896a973131be8ee",[154,56,133,235]]}],"2526d":[13091760,{"ara":[2048,544395,"027e3204c5df3153ea79b983baef007c4a35054d9d848110615d19347569b49e","b3a8c7ffe6c49f9aed8537d9df94318782568b72238b96d4e10d02b54f86f73c",[41,6,212,167]],"bra":[960512,486150,"683d23424694e7711d53480bbd2e14ac0e3cb46ae0043845a800da44107f4d92","8c9feff478792aed7ff9b79f923a3a7215a9879f3fb749e69fb3a73e93185fdf",[246,198,48,11]],"chi":[1447936,456924,"15bf37d6333322ad2c5704e2e7f3f0d2cf36fbbbc199cfbea9e3e53c5c801c4d","c0ef6fbec481acd257f18da820bbbd80011cfdc0a5d7beac181a79a21f7eb11c",[167,172,125,59]],"eng":[5484544,475769,"e8edc8ac1aa36c15b4f3fb07b0e9d2bffe605bb17252608c67724eecccccf2c5","78a2815cdce57f6ce857d42504536b909f1eb5fad2d494876f4f1baacbe65ef4",[19,229,85,144]],"fra":[5961728,499744,"99a7e78d4371c0d0c3c078aca6d9282a47df9cca3e97c8fcd50d0123f5e91be2","726d83b170d6fbf16f9775d3883e349f8e049ea23b2bd3f44c6b83c77793498e",[92,41,255,231]],"ger":[6463488,517494,"c283e9c6b7ff8b6e44ca6d008314960611e73541d7fa2152e9f98c7758cc7d3f","7f5b18a1fbad857985d1e889f59187ef08916722926e0ae983d0c9832f3c9688",[93,26,61,210]],"gre":[6981632,638713,"6f6f4260787e083c7a5c28762a9f92bd414211e8240b16d717287625be39e780","6e25280c33d3b877970ade5bc5c29934d911628aa379c1d4e0294282f9ffa8d3",[7,100,58,251]],"ita":[7620608,487398,"508cab6e4e13e5e0aefa79e15269018a48b861450a1149e03c521782b4a760c7","a4d189af500045b8074bb0cdc7b6f2f761ff66c3bfc39076636293b0043b04d4",[122,214,81,170]],"jpn":[8108032,463338,"07a4e0713996f7c0d6550b5c61a864cb6ed0c010a14e7d8c3027dbe03fc0acd6","b472dc4ba2c0343f5f5f110f8db77dbd45d4445cc927d0ffa4ad07be1666e002",[173,164,155,194]],"kor":[8572928,456705,"b1973d5837cd80574cecfe30883b099832b33434932d0ac81d5c346a5a5f4aba","973107b8e94837306fac9dca93b74a39646a82a1301f97f46a87c234d8ec0b1f",[255,205,119,177]],"mex":[9031680,494509,"8efb684968acf80088e0b0098b9cbc48e30e97bf8191c3ec19cdb26adb9b8af3","df586cf16ded4242af03d83e088acc2217c3240f3c8695e6b5537e6defb26fad",[189,51,7,231]],"nld":[9527296,504820,"d0dee6afabfe8eacba9dd16857a294c32bdf900d57c80029cfdde21e66576788","6def02bde3feef41ecf326b2cfdaf45d759cd96e9f89a7b65ab2673a43ca7faf",[3,253,214,187]],"por":[10033152,499735,"311017b79b0bf1d2d34c69f7c9b15f7699b2b51433218e91c0c21418d0b50ba4","56c502db617da3d7a74fec9560c50f42463884ec15a7c05c19e1efd82c75598e",[245,92,225,170]],"rus":[10534912,618863,"1e50ec9c2ee63df7ab85345fec0f46c8f4afa3de74cfac7ffdeed0f77e015e13","7b261ba5a49f8ceb461e7cb6dd3785dc8783221a3c62c7371ba14894bb777344",[138,88,113,98]],"spa":[11155456,490884,"dd5bbe959623d2b91f53483b3589ca91fd0ce0dfd1590b5775a06e86cce8efcc","002e2cd33a9c71b4215df9cd6b080b8f3364a3ada3ac781f61adf95dfea659d9",[24,43,243,161]],"swe":[11646976,476418,"fac9cfeb65885987e0f4cfda29c629a29bfee102fbbc6f819802b6167509f19b","53dbe586482b99ed6a6f89049bf7b8b8939c2119739400dab6e87c90dea94dea",[229,177,208,219]],"tur":[12124160,503946,"a71e68c9783d0914add546dcf65c3fd1ff21002ef3ef7d4f1156576f01208c30","857227f84b1b62959d788388e3746a559a7a1e8dae8927fcc65e0de3b68d15c1",[234,198,159,42]],"zha":[12630016,457415,"e0bfdc4033c2e6f797e2be684d16ec56d51a88f708dad058ba2c0db7f8275c7d","45d744ac0cfe39b66f57ce5f0381607738b13d002db2a2d4331283668b8e4ea5",[73,26,133,241]]}],"2526c":[61370344,{"ara":[2048,544394,"285983a93e03c9b4a2125659e538af1ae2c2170badb850536bb8040b84788514","a4b6be587c18705ed8df97cc2016f9144445906a293cf27a230c73f879f3bd38",[194,123,212,165]],"bra":[26079232,486150,"0dfc90337a788f9dee39fd34d97cec78b8134db724bccd1309a89a7137369157","aae7092fa23ce07ae398e2f94bca5dc243c8032e87cfa4d24f2b8df7cfa8388e",[207,6,48,9]],"chi":[26566656,456924,"6f0ae4f65fd4cbd4f50d6a1f7716e337c37953ef4d912c43655aef89e2c01f74","29b27cfbbee4ed456d5511cf4588386959060c8ed8cfe400175ddf56fc0fca5f",[23,69,125,57]],"eng":[37898240,475769,"4d6a75dbc4af534c54baab44f8a1965a638cc8473680124e61e213daba95f7ab","f2b55033a55df54890ba0900f3f2ca895b8ce832bafdc4bba44346b1a6136d3e",[50,16,85,142]],"fra":[38375424,499743,"fbf3c35d86d8ec6ea2da165516bf8df4f9aab5782436245c72366c053a6c0f2b","d0f033ec636a6fb38da700fd6931fb506f2b945c26e1962f31da68bb8cc9ab08",[253,83,255,229]],"ger":[38877184,517494,"68131f9d22f79319acf009ca6461314f9685d65375bc6fefd40d7226a6470537","aebdab3833ce07624be086857f579f59d8dce39c0dfc1ed11bf198860b662376",[17,207,61,208]],"gre":[39395328,638713,"0b131856e7eaff9ff258b76e1df35a7a317292ed6549c2f282bf071ebd7c8702","02b56709a2d87dda5911107a9fe2abf089f53e8e6fc5746104c9a32505b42ecf",[72,245,58,249]],"ita":[40034304,487398,"3c1fd7287a0a239755e60e58d09de5650065d7dfe4bf2988ef26479344e116a5","977970518437366663869df5094ce4a0c924195127d09d85486a9479e48ff1fd",[85,129,81,168]],"jpn":[40521728,463338,"65afef3080ecbdae66d01c6f138259f2326c09b5aaa1be0b15b88e4b65a98821","d1be233575b91f776f962fbf14cff8271365d7733278f37d0afe2138b7ab835d",[24,232,155,192]],"kor":[40986624,456709,"41c4453aaf1c99a0c7ba4447e6bf52e0182a978d50880091b74302ed3e5f6ad6","bf0bc14080b9f081702094f829d540bad233a89e6ac1de6748bda530c4a838ba",[203,212,119,175]],"mex":[41445376,494509,"d124b42f62e9418d549e850301260cf9204445d09b165ae0dc4bb6975fc38852","210074d4aa5ab8871054fa5486737f461376d8ac05d67bcc3e7da12aac12e44f",[128,20,7,229]],"nld":[57479168,504818,"55b0d1b5b7f25cd91a94e8a2af8368b02803c8844d3133448a24e67dcf632c64","5ea7e68a3f638f83968432952a78ccd833718a43f156a27dd0718cad887c2aad",[177,67,214,185]],"por":[57985024,499735,"65c6789a3f5a9a400e9bee18f0577cc1ed9631f6be6d8216bc365cb3461f6edc","eae9299cffefeb2a6139f2321472c84bd95e26054cec2154341effd403ca9260",[205,75,225,168]],"rus":[58486784,618863,"f2a4553a6f86a4a3886597fd2e53bcb955f5d2b69607058667bb50653736569f","2ce74c8a5040ce1f4da021cbc54e242e8bb75feb9c90c1a0e241f335f2015f7e",[82,42,113,96]],"spa":[59107328,490884,"584d8cd19d5f7fac0ade0f9b81dccbb2b9aec86d826917bfcbfa0639ca29e728","30ea172e8e358cfbd4ed2da58f0eb182bf86f6c91e524bcbdc80607e64bc2dab",[218,8,243,159]],"swe":[59598848,476418,"d28c964efa15914dc778c583150ff6adb624f96aedcae37f5f5c701b3fb20082","fb7d0315b14196232c4365012eff2552d05d2d82f7e380961b40c5ab62e2466c",[223,104,208,217]],"tur":[60076032,503946,"a8814de0f6bf798c9c495690b602dbfea44c70f0d7a7bbd71014f7ede8a4a9e6","70675c0bf4dc8107598969cdf48b15f0f2f6fc27db53212ffbbafe4723c934bf",[174,125,159,40]],"zha":[60581888,457415,"1cc009e83d4dbcb785d4ae62968d470a15c818306cc447a5fafae3e0fdcb71cc","c676c14247a1264a38f6ea080e3ef3d4fc476157fff2d038caad603dda73529b",[185,115,133,239]]}],"2526b":[129735920,{"ara":[2048,616105,"d83c6bae9434b845bcb15d215f1b4a234f6071d7f3d8a06204b4562917615564","8378ba9d84c13d9aba165c11ad3255f9b6cd5aa3336b443bbc5fa2a323c56322",[254,231,212,162]],"bra":[55222272,529597,"dfed19823c60f8d9b73288e16b9673df3fa5caa97f7e780469824039b74969ca","f99a7db4ac47eb526f774e42a5bc6b51ab9a011b4186b39eb85f4eb2975ab8b9",[135,177,48,6]],"chi":[55752704,480118,"66bf33f15cec7d15d73644dca4149dbae02cb105079d1d786700e29c103f46eb","e984aa826e2324c17f8f57fe7fbcdfe26dc8bc124ccdfbcb288237e583e6104a",[254,54,125,54]],"eng":[121057280,512835,"d379d1cd21a60972139cb0c51f4136ae63696ce00c7362fe50dcab04acb8071d","4351a0c7d67fcaa67b5d25423daa8a1f43e5c08a5541c3d3d4329115e3cf2055",[118,36,85,139]],"fra":[121571328,546087,"7676840c1cb89ceeff21f376dbc66768f0dafac91cbff64cde355669c693d61b","11b73528ba88ccebc2d97ad59fefcd31b5865dd0f9bc13ad89faf8cba51c8bd0",[72,32,255,226]],"ger":[122118144,560661,"76bd99f294f11b0b8b4b27ac7af361399a5770f39186dab5ad51c8de6e218184","b2d10a68cd34c683dfa28f149040b8fa572bd1239352d870c6d5014ce32abeb3",[131,136,61,205]],"gre":[122679296,738110,"61ee655c7e15e11ead1e78557b7270b375f6a98f82878e93d38023a64ec0b25e","0e75c3ebf969e11d43e5d062a01f1fc34785581c2e078d2e8562b58c8b1b8fe1",[215,96,58,246]],"ita":[123418624,530945,"4eec81c1c6d81abb4c8185d725b572747932f8b948ad2c06860bb35e1e4afa38","f38814c226af4172a855645584ee42aedb51ab36ba674cc3c0b89c8d2960d8b6",[19,63,81,165]],"jpn":[123951104,516447,"c7e9f870e9d95d00456b4ed71e45061541fb4e270b22285416c02eddf7075c23","558b20833df191686343438ce8253bcf3b383927aee3773826d0d54667cc488c",[248,164,155,189]],"kor":[124469248,503279,"0fd755fa25b0d54c31421ef55b78b05bfa69228ca62cbe9fb714fd6d25a178a3","4063c66fb464f2343efb3b0efa3f66a601ad94010d5763f03730e772b590e0fe",[108,95,119,172]],"mex":[124973056,538746,"168bc35e553dbd82baa12c2cb0cf8e8e55a93eceac49847a580e4f4b499baf3d","a5a7a20ef5153989f96dd4148dd9d51f802d311be96223e0e196c1ae0bc3c7c2",[14,62,7,226]],"nld":[125513728,550084,"75ddf08c0f336b4e1b22082872635c9143226413e31251a1692757d8f4502613","807bb5da6d19e89098c999e72324f18817f53c754a7185ab691f144a328f8d9a",[19,237,214,182]],"por":[126064640,542018,"e6e50e8874d4c9dd4896c565c191660287198a661d8c02984d68fe8f37ff97e4","0166b5cdbe24cce3166b7d8c6eb6fea7806881dc675e7892b9817271a3922a71",[133,148,225,165]],"rus":[126607360,708835,"35b071f11e615d3afa07e03ccbd76c6b4bf50efa1f35d804f7aa80b6a7e7c6b9","3b953ed74c9783d792ef92828b2a7fb8de0b97cdde75eba3522aedef3a942d99",[236,148,113,93]],"spa":[127318016,535838,"6a3404a4cf0816f3ae966e13aefa9845eaf2bf6e2fcbee26cf5b0cf7ebe7eac3","f74791fba1e3bdcae10efde98365a8ad18014c40903dbaf1f3d48cbc74a1f04a",[102,88,243,156]],"swe":[127854592,515208,"f855a0d10108fb353d40b6289f757ba3fafff3e6f16335ae98714160bc5595a0","ba432c39262520365bb8fb0304d5682feecdf9377375c60277162fb7ccf37e6b",[219,5,208,214]],"tur":[128370688,548001,"9694fbf1f2eac36ccb432d2fb99769af990b64a1fd6a82b9f31a8bfb74c34ac5","50b164f919e6da6a21db60cdb6db7ec5d9477ec8f950e45cff8ecda73588edfb",[61,183,159,37]],"zha":[128919552,480745,"534834622c983fc9be9802c36b10d9d1f7f6c27c72a7a22877fe6355d76f715d","ceee4c7cfd342b9bf65d3835751ad46e3d537582ffec59f974911c0a9cfa3ee7",[162,17,133,236]]}],"2526a":[91510328,{"ara":[2048,616105,"98cbe13ebe05a9c84ae6edebf11e2bd802eff257a064b2d5a54a5d2539a8d5e9","866f1876359439caf7f6f7b1227be4aef2da9128dfb56e4971cb71086d26461e",[245,118,212,161]],"bra":[58851328,529597,"7f1572d40909028edddf61f59e14b9a826094a1f9503d2d6d659413f3e7d7454","e50d89436783cfbddf557ad43d4b7484f82da548d0785d4fbd36b42d1fdb0b88",[127,136,48,5]],"chi":[59381760,480118,"b89fb8be3d4f593e6458f8f8f3d1a6c0ac0aeef449307f28dcef779c6cb344dd","ae38647851134fdb11132cd26c168b07358ec679e6cab386de38d2d597923c9f",[246,91,125,53]],"eng":[80160768,512835,"0214ddf263df8955ce88f76d5b09738f7859520a3e81c6bb8dc1c83bcd5c166d","c46728c249a8b3dfb2e0a70283586f8787a7a724250f192f8b03deea6bd4500f",[110,104,85,138]],"fra":[80674816,546087,"e5349f52ca1897e85c891084282e9b422d182fe597d8c9e9dc0e86e47ae8eeef","32f731cabbeabae9ab90b34ca2fce5ab6bb30622415c263f428d61cd550b04cd",[63,199,255,225]],"ger":[81221632,560661,"1561ff9e82bb316c80ca57e5e184bb2b6ce1242295b0fb12896588eeb62ac1df","dfb41a850a5e9ea506d3900f8cd6f10f6d2077f3fa400c56f073299ebd02024b",[123,44,61,204]],"gre":[81782784,738110,"3b6c7cafde6aeed44a006ee58684a30f042d2e847e2f06152ef21edef9f455de","5b2d7e1c39d46d741788363aa16beb250647cdc7c72cb756147737f59baa8339",[204,25,58,245]],"ita":[82522112,530945,"6ea4bf82c4d82f5ccd6436c43d2b984b958ebcf4a2793eff8c51dbd7f95b1d40","250bcabbb501d07acb26ddf4099cc2beb7206da1b6b9007487be589478cb3f50",[10,217,81,164]],"jpn":[83054592,516447,"c28dd0dd1df00b08bbf5df0680b9abda3a806c72d703b2a3eca28cc1a290b7eb","d3ac56072f98558b336a53d880a3d14ba9fad5fb0659530f3134341ed540c924",[239,84,155,188]],"kor":[83572736,503279,"07d22c6226853080098978857b6468e8c1d87433238e071fe552a5887eb338bb","cef0b5975631f616d36ff3b59de518a48051e78f62ad1e3068ce4b37db403f0d",[99,228,119,171]],"mex":[84076544,538745,"4684f9c0667dd6b78d5c0ec27c2420719507936fc7496fe54f30bc6a0b75fe96","8fa18405e0893a8e41268973dc89d589c3393daf37df996a2248e33ee83076d9",[5,216,7,225]],"nld":[87285760,550084,"901c0253ac60fb0d12dc3878ca9d9f27e801aa666faa3021ea60d69045e37e1f","8dc1caab6510320008b5e3339d85a3cce389c996a5d863b42a4244b05eacfde3",[11,239,214,181]],"por":[87836672,542018,"679263313250a2ae875353efd561adbd80f5f2c0deca190511c3c58951d6feb8","ea41c004583f19cdbfbcbc456f67b3e29d4c5f6484d7db8ed12fb016e5f1676d",[125,43,225,164]],"rus":[88379392,708835,"e87e73a0113324bb063699b3960fc1259d98aee8a5a5e5eebe9949779b1edeaf","570d6d9bf4490b33a6d02c948b99f2b95b4dfb64f57771b421f57fa470e8e2be",[225,193,113,92]],"spa":[89090048,535838,"4620a9f77f51db5f837b9a0802cfc944c85dda484d756623d4a970e42b2986d7","26c417fada044ad802f46e27aeb7bf8b982f389e5108bfc57159fdcd37e07b6d",[93,226,243,155]],"swe":[89626624,515208,"7fea6e839e8288b1e122b2c655b4d1dcf021225242b9865ce18b642b5f101cc8","4b2d4eab9d0d8f3f3f75a277e2b37a6c12d83ff4f6081edacbad091ea0f75a8e",[210,216,208,213]],"tur":[90142720,548001,"a3852bcce9e682f856a9f6bb34ec35d04aeda862be5d0ca501e70983a05ee817","9d823a5cb3cb1d5627f8e9187f01a017d2fd8062165384a0246159d5f60f157b",[53,237,159,36]],"zha":[90691584,480745,"7b5786eeadfb42d5fed97730935bf6fdcb3f8116659829fc3f1e6ea3da38f55e","9d0c2e1563c5843f47c66db5df2ab0d97550bc1e8cf46a8f56bfbe77f4b83163",[154,54,133,235]]}]}'
    $download=Join-Path (Split-Path -Parent $root) 'download'
    foreach($version in @('25263','25262c','25262b','25262a','25262','2526d','2526c','2526b','2526a')){
        $cpk=Join-Path $download "data_s$version.cpk"
        if(!(Test-Path -LiteralPath $cpk -PathType Leaf)){continue}
        $info=$recipes.PSObject.Properties[$version]
        if(!$info){throw 'Unrecognised update'}
        $file=[IO.BinaryReader]::new([IO.File]::OpenRead($cpk))
        try {
            if($file.BaseStream.Length -ne $info.Value[0]){throw 'Unexpected update size'}
            $batch=@()
            foreach($row in $info.Value[1].PSObject.Properties){
                $file.BaseStream.Position=$row.Value[0]
                $value=New-PrologueTable ($file.ReadBytes($row.Value[1])) $row.Value
                $leaf="fl26-$version-$($row.Name).str"
                $key="content/touchline-menu/$leaf"
                $stage=Join-Path $backup $leaf
                $dest=Get-ContainedPath $root $key
                [IO.File]::WriteAllBytes($stage,$value)
                $batch+=@{path=$key;source=$stage;after=(Get-Sha $stage);before=$(if(Test-Path -LiteralPath $dest){Get-Sha $dest}else{$null})}
            }
            if($batch.Count -ne 18){throw 'Incomplete language set'}
            return $batch
        } finally {$file.Dispose()}
    }
    throw 'No supported FL26 update found'
}
if($classic){
    try {$changes+=@(Get-PrologueOverlays)}
    catch {Write-Warning "Keeping native BAL menu without Prologue. $($_.Exception.Message)"}
}

$newIni=Join-Path $backup 'sider.ini.installed'
if($hasBom){$updated=$encoding.GetString($iniBytes,0,3)+$updated}
[IO.File]::WriteAllBytes($newIni,$encoding.GetBytes($updated))
$changes+=@{path='sider.ini';source=$newIni;after=(Get-Sha $newIni);before=(Get-Sha $iniPath)}
$receipt=@{schema=1;edition=$manifest.edition;language=$manifest.language;glow=(!$SkipGlow);palette=(!$SkipPalette);version=$manifest.version;status='prepared';files=@($changes | ForEach-Object {@{path=$_.path;before=$_.before;after=$_.after}})}
$receiptPath=Join-Path $backup 'receipt.json'
# Finish and verify every backup before installing or retiring any file.
foreach($change in $changes){
    if($null -ne $change.before){Copy-Checked (Get-ContainedPath $root $change.path) (Get-ContainedPath (Join-Path $backup 'files') $change.path) $change.before}
}
$receipt | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath $receiptPath -Encoding UTF8
try {
    foreach($change in $changes){
        $target=Get-ContainedPath $root $change.path
        if($null -ne $change.after){Copy-Checked $change.source $target $change.after}
        elseif(Test-Path -LiteralPath $target){Remove-Item -LiteralPath $target}
    }
    $receipt.status='installed'
    $receipt | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath $receiptPath -Encoding UTF8
} catch {
    foreach($change in $changes){
        $target=Get-ContainedPath $root $change.path
        if($null -ne $change.before){Copy-Checked (Get-ContainedPath (Join-Path $backup 'files') $change.path) $target $change.before}
        elseif(Test-Path -LiteralPath $target){Remove-Item -LiteralPath $target}
    }
    $receipt.status='rolled-back';$receipt | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath $receiptPath -Encoding UTF8
    throw
}
Write-Output "Installed Touchline Menu $($manifest.version). Restart Sider and Football Life."
Write-Output "Badge glow enabled = $(!$SkipGlow). Touchline palette enabled = $(!$SkipPalette)."
Write-Output "Backup: $backup"
