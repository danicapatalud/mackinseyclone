$f = [System.IO.File]::ReadAllText("mckinsey-replica (2).html", [System.Text.Encoding]::UTF8)

# 1. Add id to the Tech & AI anchor
$f = $f.Replace('<a href="#">Tech &amp; AI</a>', '<a href="#" id="techAiLink">Tech &amp; AI</a>')
Write-Host "id added:" ($f -match 'id="techAiLink"')

# 2. Remove the old broken JS handler (querySelector loop)
$marker = '// ── Tech & AI modal'
$si = $f.IndexOf($marker)
if ($si -lt 0) { $marker = '// Tech & AI top-nav link'; $si = $f.IndexOf($marker) }
if ($si -ge 0) {
    # find the closing }); of the forEach block
    $se = $f.IndexOf('});', $si)
    if ($se -ge 0) {
        $se = $se + 3
        $f = $f.Substring(0, $si) + $f.Substring($se)
        Write-Host "Old JS removed"
    }
}

# 3. Insert clean JS before </script>
$newJs = @"

  // Tech & AI modal
  var taiModal = document.getElementById('taiModal');
  var taiClose = document.getElementById('taiClose');
  var techAiLink = document.getElementById('techAiLink');

  function openTaiModal() {
    taiModal.classList.add('open');
    document.body.style.overflow = 'hidden';
  }
  function closeTaiModal() {
    taiModal.classList.remove('open');
    document.body.style.overflow = '';
  }

  if (techAiLink) {
    techAiLink.addEventListener('click', function(e) {
      e.preventDefault();
      e.stopPropagation();
      openTaiModal();
    });
  }
  if (taiClose) { taiClose.addEventListener('click', closeTaiModal); }
  document.addEventListener('keydown', function(e) {
    if (e.key === 'Escape') closeTaiModal();
  });

"@

$closeScript = '</script>'
$idx = $f.LastIndexOf($closeScript)
$f = $f.Substring(0, $idx) + $newJs + $f.Substring($idx)

[System.IO.File]::WriteAllText("mckinsey-replica (2).html", $f, [System.Text.Encoding]::UTF8)
Write-Host "getElementById in JS:" ($f -match "getElementById\('techAiLink'\)")
Write-Host "Done"
