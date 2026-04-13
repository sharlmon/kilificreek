$pages = @(
    @{ name = "about-us.html"; img = "https://i.postimg.cc/K81mtjLV/Majajani-Partyieee32.jpg"; title = "About Us"; headings = @("About Us") },
    @{ name = "team.html"; img = "./static/images/team/KEVIN-MWACHIRO.png"; title = "Our Team"; headings = @("MEET THE CREATIVE BRAINS") },
    @{ name = "events.html"; img = "./static/images/5.jpg"; title = "Events"; headings = @("KCF 2026", "KCF 2025") },
    @{ name = "contact-us.html"; img = "./static/images/8.jpg"; title = "Contact Us"; headings = @("GET IN TOUCH", "FESTIVAL HQ") }
)

foreach ($p in $pages) {
    if (Test-Path $p.name) {
        $content = Get-Content -Path $p.name -Raw -Encoding utf8
        
        $hero = @"

    <div class="relative w-screen h-80 bg-[url($($p.img))] bg-cover bg-center bg-fixed text-center grid place-items-center pt-16 grayscale-90">
        <h1 class="text-white text-center text-5xl md:text-5xl lg:text-7xl xl:text-7xl font-bold " style="font-family: 'SNOWMAS', sans-serif; text-shadow: 2px 2px 4px rgba(0,0,0,0.5);">$($p.title)</h1>
    </div>
"@

        # Insert hero if not there
        if ($content -notmatch "SNOWMAS.*$($p.title)") {
            $content = $content -replace "</script>", "</script>`n$hero"
        }

        # Replace heading fonts
        foreach ($h in $p.headings) {
            $content = $content -replace "family: 'Times New Roman', Times, serif;`">($h)", "family: 'SNOWMAS', sans-serif;`">$($h)"
        }
        
        # Specific cleanup for about-us extra box
        $aboutBoxPatt = '(?s)<div class="bg-white/40 backdrop-blur-2xl px-12 py-6 rounded-3xl border border-white/20 shadow-2xl">.*?</div>'
        $content = $content -replace $aboutBoxPatt, ""

        Set-Content -Path $p.name -Value $content -Encoding utf8
        Write-Host "Applied heroes and fonts to $($p.name)"
    }
}
