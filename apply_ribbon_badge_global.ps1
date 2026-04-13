$htmlFiles = Get-ChildItem -Path . -Filter *.html -Recurse | Where-Object { $_.FullName -notlike "*extracted_kilifi*" -and $_.FullName -notlike "*_old.html" }

foreach ($file in $htmlFiles) {
    $content = Get-Content -Path $file.FullName -Raw -Encoding utf8
    
    # Identify depth for path resolution
    $depth = ($file.FullName.Replace((Get-Location).Path, "").ToCharArray() | Where-Object { $_ -eq [char]'\' }).Count
    # Adjust depth: root is depth 1, subfolders are depth 2, etc.
    $relativePath = ""
    for ($i = 0; $i -lt ($depth - 1); $i++) { $relativePath += "../" }
    if ($relativePath -eq "") { $relativePath = "./" }

    $navbarHtml = @"
    <!-- Navbar -->
    <nav id="navbar" class="fixed w-full transition-transform duration-300 transform-gpu z-50 bg-amber-900/70 backdrop-blur-md text-white shadow-xl h-16 md:h-20 flex items-center">
        <div class="container mx-auto px-4 md:px-12 lg:px-24 flex justify-between items-center relative h-full">
            <!-- True Floating Logo Badge -->
            <div class="absolute -top-2 left-4 md:left-12 lg:left-24 z-50">
                <a href="${relativePath}index.html" class="block transform hover:scale-105 transition-transform duration-300">
                    <img class="h-24 md:h-40 w-auto object-contain drop-shadow-[0_10px_20px_rgba(0,0,0,0.5)]" 
                         src="${relativePath}static/images/logo/logo.png" 
                         alt="Kilifi Creek Festival Logo" />
                </a>
            </div>

            <!-- Spacer for logo -->
            <div class="w-16 md:w-32 lg:w-40"></div>

            <!-- Desktop Navigation -->
            <ul class="hidden md:flex items-center gap-6 lg:gap-8 uppercase text-xs lg:text-sm font-bold tracking-widest">
                <li><a href="${relativePath}index.html" class="hover:text-amber-300 transition-colors">Home</a></li>
                <li><a href="${relativePath}about-us.html" class="hover:text-amber-300 transition-colors">About Us</a></li>
                <li><a href="${relativePath}team.html" class="hover:text-amber-300 transition-colors">Our Team</a></li>
                <li><a href="${relativePath}events.html" class="hover:text-amber-300 transition-colors">Events</a></li>
                <li><a href="${relativePath}contact-us.html" class="hover:text-amber-300 transition-colors">Contact</a></li>
                <li>
                    <a href="https://filmfreeway.com/KilifiCreekFestival" target="_blank"
                       class="inline-flex items-center gap-2 px-6 py-3 bg-yellow-600 hover:bg-yellow-500 text-white rounded-sm transition-all shadow-lg font-black italic">
                        🎬 SUBMIT FILM
                    </a>
                </li>
            </ul>

            <!-- Mobile Menu Button -->
            <button id="menu-btn" class="md:hidden flex items-center text-white p-2">
                <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="2" stroke="currentColor" class="w-8 h-8">
                    <path stroke-linecap="round" stroke-linejoin="round" d="M4 6h16M4 12h16m-7 6h7" />
                </svg>
            </button>
        </div>
    </nav>

    <!-- Mobile Menu Overlay -->
    <div id="mobile-menu" class="fixed inset-0 z-[100] bg-amber-950/98 flex flex-col items-center justify-center space-y-8 transform translate-x-full transition-transform duration-500 md:hidden">
        <button id="menu-close" class="absolute top-6 right-6 text-white p-2">
            <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="2" stroke="currentColor" class="w-10 h-10">
                <path stroke-linecap="round" stroke-linejoin="round" d="M6 18L18 6M6 6l12 12" />
            </svg>
        </button>
        <a href="${relativePath}index.html" class="text-2xl font-bold text-white uppercase tracking-widest hover:text-amber-400">Home</a>
        <a href="${relativePath}about-us.html" class="text-2xl font-bold text-white uppercase tracking-widest hover:text-amber-400">About Us</a>
        <a href="${relativePath}team.html" class="text-2xl font-bold text-white uppercase tracking-widest hover:text-amber-400">Our Team</a>
        <a href="${relativePath}events.html" class="text-2xl font-bold text-white uppercase tracking-widest hover:text-amber-400">Events</a>
        <a href="${relativePath}contact-us.html" class="text-2xl font-bold text-white uppercase tracking-widest hover:text-amber-400">Contact</a>
        <a href="https://filmfreeway.com/KilifiCreekFestival" target="_blank" class="px-8 py-4 bg-yellow-600 text-white font-black italic rounded-sm shadow-xl">🎬 SUBMIT FILM</a>
    </div>

    <script>
        let prevScrollPos = window.pageYOffset;
        const navbar = document.getElementById("navbar");
        window.onscroll = function () {
            let e = window.pageYOffset;
            navbar.style.transform = prevScrollPos > e ? "translateY(0)" : "translateY(-100%)", prevScrollPos = e
        };

        const menuBtn = document.getElementById("menu-btn");
        const menuClose = document.getElementById("menu-close");
        const mobileMenu = document.getElementById("mobile-menu");

        if (menuBtn && menuClose && mobileMenu) {
            menuBtn.addEventListener("click", () => {
                mobileMenu.classList.remove("translate-x-full");
                document.body.style.overflow = "hidden";
            });

            menuClose.addEventListener("click", () => {
                mobileMenu.classList.add("translate-x-full");
                document.body.style.overflow = "";
            });

            mobileMenu.querySelectorAll("a").forEach(a => a.addEventListener("click", () => {
                mobileMenu.classList.add("translate-x-full");
                document.body.style.overflow = "";
            }));
        }
    </script>
"@

    # Regex to catch the entire old navbar block (either overlay or traditional)
    $pattern = '(?s)<!-- Navbar -->.*?<script>.*?</script>'
    
    if ($content -match $pattern) {
        $newContent = $content -replace $pattern, $navbarHtml
        Set-Content -Path $file.FullName -Value $newContent -Encoding utf8
        Write-Host "Updated: $($file.Name)"
    } else {
        # Fallback for search
        Write-Host "No match for $($file.Name)"
    }
}
