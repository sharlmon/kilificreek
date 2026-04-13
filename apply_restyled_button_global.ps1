$htmlFiles = Get-ChildItem -Path . -Filter *.html -Recurse | Where-Object { $_.FullName -notlike "*extracted_kilifi*" -and $_.FullName -notlike "*_old.html" }

foreach ($file in $htmlFiles) {
    # Use UTF8 encoding explicitly for reading
    $content = [System.IO.File]::ReadAllText($file.FullName, [System.Text.Encoding]::UTF8)
    
    # Identify depth for path resolution
    $depth = ($file.FullName.Replace((Get-Location).Path, "").ToCharArray() | Where-Object { $_ -eq [char]'\' }).Count
    $relativePath = ""
    for ($i = 0; $i -lt ($depth - 1); $i++) { $relativePath += "../" }
    if ($relativePath -eq "") { $relativePath = "./" }

    $navbarHtml = @"
    <!-- Navbar -->
    <nav id="navbar" class="fixed w-full transition-transform duration-300 transform-gpu z-50 bg-[#0a0a0a]/85 backdrop-blur-xl text-white border-b border-white/5 h-16 flex items-center shadow-2xl">
        <div class="container mx-auto px-4 md:px-12 lg:px-24 flex justify-between items-center relative h-full">
            <!-- Integrated Flush Logo -->
            <div class="h-full flex items-center">
                <a href="${relativePath}index.html" class="h-full flex items-center group transition-all duration-300">
                    <img class="h-full w-auto py-1 object-contain transition-transform group-hover:scale-[1.02]" 
                         src="${relativePath}static/images/logo/logo.png" 
                         alt="Kilifi Creek Festival Logo" />
                </a>
            </div>

            <!-- Desktop Navigation -->
            <ul class="hidden md:flex items-center gap-8 uppercase text-[11px] lg:text-xs font-bold tracking-[0.2em] h-full">
                <li><a href="${relativePath}index.html" class="hover:text-amber-500 transition-colors py-2">Home</a></li>
                <li><a href="${relativePath}about-us.html" class="hover:text-amber-500 transition-colors py-2">About Us</a></li>
                <li><a href="${relativePath}team.html" class="hover:text-amber-500 transition-colors py-2">Our Team</a></li>
                <li><a href="${relativePath}events.html" class="hover:text-amber-500 transition-colors py-2">Events</a></li>
                <li><a href="${relativePath}contact-us.html" class="hover:text-amber-500 transition-colors py-2">Contact</a></li>
                <li class="h-full flex items-center">
                    <a href="https://filmfreeway.com/KilifiCreekFestival" target="_blank"
                       class="ml-4 px-6 py-2.5 bg-amber-600 hover:bg-amber-500 text-white rounded-[2px] transition-all shadow-xl font-black text-[10px] tracking-[0.2em] border border-amber-400/30 uppercase flex items-center gap-2">
                        <span class="opacity-80">&#127916;</span> SUBMIT FILM
                    </a>
                </li>
            </ul>

            <!-- Mobile Menu Button -->
            <button id="menu-btn" class="md:hidden flex items-center text-white/80 hover:text-white p-2 transition-colors">
                <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="1.5" stroke="currentColor" class="w-7 h-7">
                    <path stroke-linecap="round" stroke-linejoin="round" d="M3.75 6.75h16.5M3.75 12h16.5m-16.5 5.25h16.5" />
                </svg>
            </button>
        </div>
    </nav>

    <!-- Mobile Menu Overlay -->
    <div id="mobile-menu" class="fixed inset-0 z-[100] bg-[#050505]/fb backdrop-blur-2xl flex flex-col items-center justify-center space-y-10 transform translate-x-full transition-transform duration-500 md:hidden">
        <button id="menu-close" class="absolute top-8 right-8 text-white/50 hover:text-white p-2 transition-colors">
            <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="1.5" stroke="currentColor" class="w-9 h-9">
                <path stroke-linecap="round" stroke-linejoin="round" d="M6 18L18 6M6 6l12 12" />
            </svg>
        </button>
        <a href="${relativePath}index.html" class="text-xl font-medium text-white/70 hover:text-white uppercase tracking-[0.3em] transition-all">Home</a>
        <a href="${relativePath}about-us.html" class="text-xl font-medium text-white/70 hover:text-white uppercase tracking-[0.3em] transition-all">About Us</a>
        <a href="${relativePath}team.html" class="text-xl font-medium text-white/70 hover:text-white uppercase tracking-[0.3em] transition-all">Our Team</a>
        <a href="${relativePath}events.html" class="text-xl font-medium text-white/70 hover:text-white uppercase tracking-[0.3em] transition-all">Events</a>
        <a href="${relativePath}contact-us.html" class="text-xl font-medium text-white/70 hover:text-white uppercase tracking-[0.3em] transition-all">Contact</a>
        <a href="https://filmfreeway.com/KilifiCreekFestival" target="_blank" class="px-10 py-4 bg-amber-600 text-white font-black tracking-[0.2em] rounded-[2px] shadow-xl mt-4 uppercase flex items-center gap-3">
            <span>&#127916;</span> SUBMIT FILM
        </a>
    </div>

    <script>
        (function() {
            let prevScrollPos = window.pageYOffset;
            const navbar = document.getElementById("navbar");
            if (navbar) {
                window.addEventListener('scroll', function() {
                    let e = window.pageYOffset;
                    if (prevScrollPos > e) {
                        navbar.style.transform = "translateY(0)";
                    } else {
                        if (e > 100) navbar.style.transform = "translateY(-100%)";
                    }
                    prevScrollPos = e;
                });
            }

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
        })();
    </script>
"@

    # Regex to catch the entire old navbar block
    $pattern = '(?s)<!-- Navbar -->.*?<script>.*?</script>'
    
    if ($content -match $pattern) {
        $newContent = $content -replace $pattern, $navbarHtml
        # Use UTF8 without BOM explicitly for writing
        [System.IO.File]::WriteAllText($file.FullName, $newContent, [System.Text.Encoding]::UTF8)
        Write-Host "Restyled button and fixed encoding in: $($file.Name)"
    } else {
        Write-Host "No match for $($file.Name)"
    }
}
