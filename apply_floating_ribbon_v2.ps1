$htmlFiles = Get-ChildItem -Path . -Filter *.html -Recurse | Where-Object { $_.FullName -notlike "*extracted_kilifi*" -and $_.FullName -notlike "*_old.html" }

foreach ($file in $htmlFiles) {
    $content = Get-Content -Path $file.FullName -Raw -Encoding utf8
    
    # Identify depth
    $depth = ($file.FullName.Replace((Get-Location).Path, "").ToCharArray() | Where-Object { $_ -eq [char]'\' }).Count
    $relativePath = ""
    for ($i = 0; $i -lt ($depth - 1); $i++) { $relativePath += "../" }
    if ($relativePath -eq "") { $relativePath = "./" }

    $navbarHtml = @"
    <!-- Navbar -->
    <nav id="navbar"
        class="fixed w-full backdrop-blur-md transition-transform duration-300 transform-gpu z-50 shadow-xl items-center justify-between px-4 md:px-12 lg:px-24 h-16 bg-yellow-800/70 text-white">
        <div class="container mx-auto flex justify-between items-center">
            <div class="h-16 w-24 visible"><img class="pt-5" src="${relativePath}static/images/logo/logo.png" /></div>
            <ul class="hidden md:flex md:w-auto text-right text-bold mt-5 md:mt-0 md:border-none uppercase text-sm font-bold">
                <a href="${relativePath}index.html" class="block md:inline-block px-3 py-3 md:border-none hover:rounded-sm hover:bg-white/20">Home</a>
                <a href="${relativePath}about-us.html" class="block md:inline-block px-3 py-3 md:border-none hover:rounded-sm hover:bg-white/20">About us</a>
                <a href="${relativePath}team.html" class="block md:inline-block px-3 py-3 md:border-none hover:rounded-sm hover:bg-white/20">Our Team</a>
                <a href="${relativePath}events.html" class="block md:inline-block px-3 py-3 md:border-none hover:rounded-sm hover:bg-white/20">Events</a>
                <a href="${relativePath}contact-us.html" class="block md:inline-block px-3 py-3 md:border-none hover:rounded-sm hover:bg-white/20">Contact</a>
            </ul>
            <button id="menu-btn" class="md:hidden flex items-center text-white">
                <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="2" stroke="currentColor" class="w-6 h-6"><path stroke-linecap="round" stroke-linejoin="round" d="M4 6h16M4 12h16m-7 6h7" /></svg>
            </button>
        </div>
        <div id="mobile-menu" class="hidden bg-[#5D3A1A] md:hidden shadow-md">
            <ul class="space-y-4 p-4 font-medium">
                <li><a href="${relativePath}index.html" class="block md:inline-block px-3 py-3 md:border-none hover:bg-white/10 rounded">Home</a></li>
                <li><a href="${relativePath}about-us.html" class="block md:inline-block px-3 py-3 md:border-none hover:bg-white/10 rounded">About us</a></li>
                <li><a href="${relativePath}team.html" class="block md:inline-block px-3 py-3 md:border-none hover:bg-white/10 rounded">Our Team</a></li>
                <li><a href="${relativePath}events.html" class="block md:inline-block px-3 py-3 md:border-none hover:bg-white/10 rounded">Events</a></li>
                <li><a href="${relativePath}contact-us.html" class="block md:inline-block px-3 py-3 md:border-none hover:bg-white/10 rounded">Contact Us</a></li>
            </ul>
        </div>
    </nav>
    <script>
        let prevScrollPos = window.pageYOffset;
        const navbar = document.getElementById("navbar");
        window.onscroll = function () {
            let e = window.pageYOffset;
            navbar.style.transform = prevScrollPos > e ? "translateY(0)" : "translateY(-100%)", prevScrollPos = e
        };
        const menuBtn = document.getElementById("menu-btn"),
            mobileMenu = document.getElementById("mobile-menu");
        menuBtn.addEventListener("click", (() => {
            mobileMenu.classList.toggle("hidden")
        }));
    </script>
"@

    # Regex to capture the whole block from Navbar comment to the end of the script
    $fullBlockPattern = '(?s)<!-- Navbar -->.*?<script>.*?</script>'
    
    if ($content -match $fullBlockPattern) {
        $newContent = $content -replace $fullBlockPattern, $navbarHtml
        Set-Content -Path $file.FullName -Value $newContent -Encoding utf8
        Write-Host "Replaced full block in: $($file.Name)"
    } else {
        Write-Host "Failed to match full block in: $($file.Name)"
    }
}
