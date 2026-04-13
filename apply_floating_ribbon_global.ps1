$htmlFiles = Get-ChildItem -Path . -Filter *.html -Recurse | Where-Object { $_.FullName -notlike "*extracted_kilifi*" -and $_.FullName -notlike "*_old.html" }

foreach ($file in $htmlFiles) {
    $content = Get-Content -Path $file.FullName -Raw -Encoding utf8
    
    # Identify depth for path resolution
    $depth = ($file.FullName.Replace((Get-Location).Path, "").ToCharArray() | Where-Object { $_ -eq [char]'\' }).Count
    if ($file.FullName -like "*\rsvp\*") { $depth = 1 } # Special case for rsvp folder if directly under root
    # Actually, let's just count slashes from project root
    $relativePath = ""
    for ($i = 0; $i -lt ($depth - 1); $i++) { $relativePath += "../" }
    if ($relativePath -eq "") { $relativePath = "./" }

    # Define the new Navbar HTML (Floating Ribbon Design)
    $newNavbar = @"
    <!-- Navbar -->
    <nav id="navbar"
        class="fixed w-full backdrop-blur-md transition-transform duration-300 transform-gpu z-50 shadow-xl items-center justify-between px-4 md:px-12 lg:px-24 h-16 bg-yellow-800/70 text-white">
        <div class="container mx-auto flex justify-between items-center">
            <!-- Logo -->
            <div class="h-16 w-24 visible"><img class="pt-5" src="${relativePath}static/images/logo/logo.png" /></div>

            <!-- Navigation Links -->
            <ul
                class="hidden md:flex md:w-auto text-right text-bold mt-5 md:mt-0 md:border-none uppercase text-sm font-bold">
                <a href="${relativePath}index.html"
                    class="block md:inline-block  px-3 py-3 md:border-none hover:rounded-sm hover:bg-white/20">Home</a>
                <a href="${relativePath}about-us.html"
                    class="block md:inline-block  px-3 py-3 md:border-none hover:rounded-sm hover:bg-white/20">About
                    us</a>
                <a href="${relativePath}team.html"
                    class="block md:inline-block  px-3 py-3 md:border-none hover:rounded-sm hover:bg-white/20">Our
                    Team</a>
                <a href="${relativePath}events.html"
                    class="block md:inline-block  px-3 py-3 md:border-none hover:rounded-sm hover:bg-white/20">Events</a>
                <a href="${relativePath}contact-us.html"
                    class="block md:inline-block  px-3 py-3 md:border-none hover:rounded-sm hover:bg-white/20">Contact</a>
            </ul>

            <!-- Mobile Menu Button -->
            <button id="menu-btn" class="md:hidden flex items-center text-white">
                <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="2"
                    stroke="currentColor" class="w-6 h-6">
                    <path stroke-linecap="round" stroke-linejoin="round" d="M4 6h16M4 12h16m-7 6h7" />
                </svg>
            </button>
        </div>

        <!-- Mobile Menu -->
        <div id="mobile-menu" class="hidden bg-[#5D3A1A] md:hidden shadow-md">
            <ul class="space-y-4 p-4 font-medium">
                <li><a href="${relativePath}index.html" class="block md:inline-block  px-3 py-3 md:border-none hover:bg-white/10 rounded">Home</a></li>
                <li><a href="${relativePath}about-us.html" class="block md:inline-block  px-3 py-3 md:border-none hover:bg-white/10 rounded">About us</a></li>
                <li><a href="${relativePath}team.html" class="block md:inline-block  px-3 py-3 md:border-none hover:bg-white/10 rounded">Our Team</a></li>
                <li><a href="${relativePath}events.html" class="block md:inline-block  px-3 py-3 md:border-none hover:bg-white/10 rounded">Events</a></li>
                <li><a href="${relativePath}contact-us.html" class="block md:inline-block  px-3 py-3 md:border-none hover:bg-white/10 rounded">Contact Us</a></li>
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

    # Use Regex to replace the entire navbar/mobile-menu/script block
    # This regex targets the structure I previously implemented
    $pattern = '(?s)<!-- Navbar -->.*?<nav id="navbar".*?</nav>\s*<script>.*?</script>'
    
    # If the file uses the Overlay style of mobile menu
    if ($content -match 'mobile-menu-overlay') {
        $pattern = '(?s)<!-- Navbar -->.*?<nav id="navbar".*?</nav>\s*<!-- Full-Screen Mobile Menu Overlay -->.*?<div id="mobile-menu".*?</div>\s*<script>.*?</script>'
    }

    if ($content -match $pattern) {
        $newContent = $content -replace $pattern, $newNavbar
        Set-Content -Path $file.FullName -Value $newContent -Encoding utf8
        Write-Host "Updated: $($file.FullName)"
    } else {
        # Fallback if the block is slightly different
        $pattern2 = '(?s)<nav id="navbar".*?</nav>'
        if ($content -match $pattern2) {
             # Still try to replace just the nav if the full block match fails
             Write-Host "Partial match (nav only) for $($file.Name)"
        } else {
            Write-Host "No match for $($file.FullName)"
        }
    }
}
