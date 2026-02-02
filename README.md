# RealSense SDK 2.0 Cinderblock

A CinderBlock for integrating the [RealSense D4xx and D5xx](https://www.realsenseai.com/products/) lines of hardware with Cinder 0.9.3-Release or later

![Color and Depth Streams rendered in Cinder](images/CiRS2Sample.png)

## Features
Currently, this is a barebones not really even wrapper that just bundles up all the dependencies and provides the ability to include said dependencies in a Tinderbox created Cinder project.

Actual Cinder wrappings, features, and additional platform support are TBDev (Linux/RPi planned in the near future)

Feel free to [shoot me a request/issue/PR](mailto:seth@goindiebro.com)

## Requirements

- **Cinder**: 0.9.3 release or later from [GitHub](https://github.com/cinder/Cinder) or [Download :: Cinder](https://libcinder.org/download)
- **RealSense Camera**: [D4xx, D5xx](https://www.realsenseai.com/products/) (tested on D415)
- **Windows 10/11**

### Dev Environment Requirements

- **Visual Studio 2022 or later**: With C++ desktop development tools
- The samples are configured to build with a `CINDER_PATH` environment variable that should point to the root folder of your Cinder installation, e.g.: `X:/dev/lib/Cinder`

## Getting Started

Install [Git LFS](https://git-lfs.com/) (for the static libs) and Clone this into your `Cinder/blocks` directory. The debug static lib is about 670M, so it might take a little bit.
  
**Building the libraries from source:**
- Clone the [RealSense SDK source](https://github.com/realsenseai/librealsense)
- Configure with `BUILD_SHARED_LIBS` disabled and build `realsense2-all` in `Debug` and `Release`
- Copy the results into `Cinder-RealSense2/lib/msw/x64/Debug/v143` and `Cinder-RealSense2/lib/msw/x64/Release/v143`

Create your Cinder Project from Tinderbox and include the `Cinder-RealSense2 block`

## Sample Code
```cpp
// Pull the depth stream and apply a color scheme for visualization
#include "cinder/app/App.h"
#include "cinder/app/RendererGl.h"
#include "cinder/gl/gl.h"
#include "librealsense2/rs.hpp"

using namespace ci;
using namespace ci::app;
using namespace std;

class RSDepthAndColorApp : public App {
public:
	void setup() override;
	void update() override;
	void draw() override;

private:
	rs2::pipeline mRsPipe;
	rs2::colorizer mRsDepthColor;

	gl::Texture2dRef mTxDepth;
};

static void prepareSettings(App::Settings* settings)
{
	settings->setWindowSize(1280, 720);
	settings->setFrameRate(30.0f);
}

void CinderRSTestApp::setup()
{
	//setup depth
	mTxDepth = gl::Texture2d::create(1280, 720);
	mRsDepthColor = rs2::colorizer(4);
	rsPipe.start();
}

void CinderRSTestApp::update()
{
	auto frames = rsPipe.wait_for_frames();
	auto depthFrame = frames.get_depth_frame().apply_filter(mRsDepthColor);
	
	mTxDepth->update(depthFrame.get_data(), GL_RGB, GL_UNSIGNED_BYTE, 0, 1280, 720);
}

void CinderRSTestApp::draw()
{
	gl::clear( Color( 0, 0, 0 ) );
	gl::setMatricesWindow(1280, 720, false);
	gl::draw(mTxDepth, mDepthRect);
}

CINDER_APP( CinderRSTestApp, RendererGl, *prepareSettings)

```
## Resources

- [**RealSense 2.0 SDK Source**](https://github.com/realsenseai/librealsense)
- [**RealSense Documentation**](https://dev.realsenseai.com/docs/docs-get-started)
- [**Cinder Documentation**](https://libcinder.org/docs/)
- [**RealSense Support Forum**](https://support.realsenseai.com/hc/en-us/community/topics)
- [**Cinder Forum**](https://discourse.libcinder.org)
