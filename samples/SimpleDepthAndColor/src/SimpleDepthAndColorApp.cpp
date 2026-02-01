#include "cinder/app/App.h"
#include "cinder/app/RendererGl.h"
#include "cinder/gl/gl.h"
#include "librealsense2/rs.hpp"

using namespace ci;
using namespace ci::app;
using namespace std;

class SimpleDepthAndColorApp : public App {
public:
	void setup() override;
	void update() override;
	void draw() override;

private:
	rs2::pipeline  mRsPipe;
	rs2::colorizer mRsDepthColor;

	gl::Texture2dRef mDepthTex;
	cinder::Rectf	 mDepthRect;

	gl::Texture2dRef mColorTex;
	cinder::Rectf	 mColorRect;
};

void SimpleDepthAndColorApp::setup()
{
	// setup color
	mColorTex = gl::Texture2d::create( 1280, 720 );
	mColorRect.x1 = 0; mColorRect.y1 = 0;
	mColorRect.x2 = 640; mColorRect.y2 = 360;

	// setup depth
	mDepthTex = gl::Texture2d::create( 1280, 720 );
	mRsDepthColor = rs2::colorizer( 4 );
	mDepthRect.x1 = 640; mDepthRect.y1 = 0;
	mDepthRect.x2 = 1280; mDepthRect.y2 = 360;

	mRsPipe.start();
}

void SimpleDepthAndColorApp::update()
{
	auto frames = mRsPipe.wait_for_frames();
	auto colorFrame = frames.get_color_frame();
	auto depthFrame = frames.get_depth_frame().apply_filter( mRsDepthColor );

	mColorTex->update( colorFrame.get_data(), GL_RGB, GL_UNSIGNED_BYTE, 0, 1280, 720 );
	mDepthTex->update( depthFrame.get_data(), GL_RGB, GL_UNSIGNED_BYTE, 0, 1280, 720 );
}

void SimpleDepthAndColorApp::draw()
{
	gl::clear( Color( 0, 0, 0 ) );
	gl::setMatricesWindow( 1280, 360, false );
	gl::draw( mColorTex, mColorRect );
	gl::draw( mDepthTex, mDepthRect );
}

static void prepareSettings(App::Settings* settings)
{
	settings->setWindowSize(1280, 360);
	settings->setFrameRate( 30.0f );
}

CINDER_APP( SimpleDepthAndColorApp, RendererGl, *prepareSettings )
